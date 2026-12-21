#include "mbcv_mbt_support.h"

#include <moonbit.h>

#include <limits.h>
#include <stdlib.h>
#include <string.h>

/*
 * =====================================================================
 * 本文件是工程中唯一直接使用 moonbit.h 的地方。
 * 已对照本机 moon 0.1.20261207 的 <moon 安装目录>/include/moonbit.h：
 *   - moonbit_string_t = uint16_t*，直接指向 UTF-16 码元；长度用
 *     Moonbit_array_length(s) 从对象头 meta 读取；构造未初始化字符串用
 *     moonbit_make_string_raw(len) 后 memcpy。
 *   - moonbit_bytes_t = uint8_t*；moonbit_make_bytes(size, init_value)
 *     返回可写的字节缓冲指针。
 *   - moonbit_make_external_object(finalize, payload_size) 返回 payload
 *     起始指针，finalize 收到的也是该 payload 指针；finalize 不得释放容器本身。
 *
 * 若升级 moon 后 moonbit.h 有变化，只需检查这几个 helper：
 *   mbt_ext_alloc / mbt_mb_string_get /
 *   mbt_make_moonbit_string_from_utf8 / mbcv_mbt_result_take_bytes
 * =====================================================================
 */

static void* mbt_ext_alloc(void (*finalizer)(void*), size_t size) {
  return moonbit_make_external_object(finalizer, (int32_t)size);
}

static char* mbt_dup_cstr(const char* s) {
  if (!s) return NULL;
  size_t n = strlen(s);
  char* p = (char*)malloc(n + 1);
  if (!p) return NULL;
  memcpy(p, s, n + 1);
  return p;
}

/* ---------- UTF-8 / UTF-16 转换（不依赖 MoonBit 运行时） ---------- */

static char* mbt_utf16_to_utf8(const uint16_t* s, size_t n, size_t* out_len) {
  char* out = (char*)malloc(n * 3 + 1);
  if (!out) {
    if (out_len) *out_len = 0;
    return NULL;
  }
  size_t k = 0;
  for (size_t i = 0; i < n; ++i) {
    uint32_t c = s[i];
    if (c >= 0xD800 && c <= 0xDBFF && i + 1 < n) {
      uint32_t lo = s[i + 1];
      if (lo >= 0xDC00 && lo <= 0xDFFF) {
        c = 0x10000 + ((c - 0xD800) << 10) + (lo - 0xDC00);
        ++i;
      }
    }
    if (c < 0x80) {
      out[k++] = (char)c;
    } else if (c < 0x800) {
      out[k++] = (char)(0xC0 | (c >> 6));
      out[k++] = (char)(0x80 | (c & 0x3F));
    } else if (c < 0x10000) {
      out[k++] = (char)(0xE0 | (c >> 12));
      out[k++] = (char)(0x80 | ((c >> 6) & 0x3F));
      out[k++] = (char)(0x80 | (c & 0x3F));
    } else {
      out[k++] = (char)(0xF0 | (c >> 18));
      out[k++] = (char)(0x80 | ((c >> 12) & 0x3F));
      out[k++] = (char)(0x80 | ((c >> 6) & 0x3F));
      out[k++] = (char)(0x80 | (c & 0x3F));
    }
  }
  out[k] = '\0';
  if (out_len) *out_len = k;
  return out;
}

static uint16_t* mbt_utf8_to_utf16(const char* s, size_t n, size_t* out_len) {
  uint16_t* out = (uint16_t*)malloc((n + 1) * sizeof(uint16_t));
  if (!out) {
    if (out_len) *out_len = 0;
    return NULL;
  }
  size_t k = 0;
  size_t i = 0;
  while (i < n) {
    unsigned char c = (unsigned char)s[i];
    uint32_t cp;
    if (c < 0x80) {
      cp = c;
      i += 1;
    } else if ((c & 0xE0) == 0xC0 && i + 1 < n) {
      cp = ((uint32_t)(c & 0x1F) << 6) | ((unsigned char)s[i + 1] & 0x3F);
      i += 2;
    } else if ((c & 0xF0) == 0xE0 && i + 2 < n) {
      cp = ((uint32_t)(c & 0x0F) << 12) | (((unsigned char)s[i + 1] & 0x3F) << 6) |
           ((unsigned char)s[i + 2] & 0x3F);
      i += 3;
    } else if ((c & 0xF8) == 0xF0 && i + 3 < n) {
      cp = ((uint32_t)(c & 0x07) << 18) | (((unsigned char)s[i + 1] & 0x3F) << 12) |
           (((unsigned char)s[i + 2] & 0x3F) << 6) | ((unsigned char)s[i + 3] & 0x3F);
      i += 4;
    } else {
      cp = 0xFFFD;
      i += 1;
    }
    if (cp < 0x10000) {
      out[k++] = (uint16_t)cp;
    } else {
      cp -= 0x10000;
      out[k++] = (uint16_t)(0xD800 + (cp >> 10));
      out[k++] = (uint16_t)(0xDC00 + (cp & 0x3FF));
    }
  }
  if (out_len) *out_len = k;
  return out;
}

static const uint16_t* mbt_mb_string_get(void* mb_string, size_t* out_len) {
  moonbit_string_t s = (moonbit_string_t)mb_string;
  *out_len = (size_t)Moonbit_array_length(s);
  return s;
}

static void* mbt_make_moonbit_string_from_utf8(const char* s, size_t len) {
  size_t u16len = 0;
  uint16_t* u16 = mbt_utf8_to_utf16(s ? s : "", s ? len : 0, &u16len);
  if (!u16) return NULL;
  moonbit_string_t out = moonbit_make_string_raw((int32_t)u16len);
  if (u16len > 0) memcpy((void*)out, u16, u16len * sizeof(uint16_t));
  free(u16);
  return (void*)out;
}

static void mbt_bytes_decref_cb(void* ctx) {
  if (ctx) moonbit_decref(ctx);
}

void* mbcv_mbt_core_mat_from_bytes_view(int32_t rows, int32_t cols, int32_t type, void* mb_bytes, int32_t len) {
  mbt_result* r = mbt_result_new();
  if (len < 0) {
    mbt_result_set_error(r, -1, "from_bytes_view: negative buffer length");
    return mbt_result_wrap(r);
  }
  moonbit_incref(mb_bytes);
  mbcv_mat* out = NULL;
  const int32_t rc = mbcv_mat_from_bytes_borrowed(rows, cols, type, (const uint8_t*)mb_bytes, (size_t)len,
                                                  mbt_bytes_decref_cb, mb_bytes, &out, mbt_result_err(r));
  if (rc != 0) {
    moonbit_decref(mb_bytes);
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

char* mbcv_mbt_string_to_utf8(void* mb_string, size_t* out_len) {
  if (out_len) *out_len = 0;
  if (!mb_string) return mbt_dup_cstr("");
  size_t n = 0;
  const uint16_t* data = mbt_mb_string_get(mb_string, &n);
  if (!data) n = 0;
  return mbt_utf16_to_utf8(data, n, out_len);
}

/* ---------- Mat 外部对象 ---------- */

typedef struct mbt_mat_obj {
  mbcv_mat* handle;
} mbt_mat_obj;

static void mbt_mat_finalizer(void* obj) {
  mbt_mat_obj* p = (mbt_mat_obj*)obj;
  if (p && p->handle) {
    mbcv_mat_delete(p->handle);
    p->handle = NULL;
  }
}

void* mbcv_mbt_mat_wrap(mbcv_mat* handle) {
  mbt_mat_obj* obj = (mbt_mat_obj*)mbt_ext_alloc(mbt_mat_finalizer, sizeof(mbt_mat_obj));
  if (!obj) return NULL;
  obj->handle = handle;
  return (void*)obj;
}

mbcv_mat* mbcv_mbt_mat_unwrap(void* mb_mat) {
  if (!mb_mat) return NULL;
  return ((mbt_mat_obj*)mb_mat)->handle;
}

typedef struct mbt_mat_list_obj {
  mbcv_mat_array* handle;
} mbt_mat_list_obj;

static void mbt_mat_list_finalizer(void* obj) {
  mbt_mat_list_obj* p = (mbt_mat_list_obj*)obj;
  if (p && p->handle) {
    mbcv_mat_array_delete(p->handle);
    p->handle = NULL;
  }
}

void* mbcv_mbt_mat_list_new(void) {
  mbt_mat_list_obj* obj = (mbt_mat_list_obj*)mbt_ext_alloc(mbt_mat_list_finalizer, sizeof(mbt_mat_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_mat_array_new();
  return (void*)obj;
}

void mbcv_mbt_mat_list_push(void* mb_list, void* mb_mat) {
  if (!mb_list) return;
  mbt_mat_list_obj* p = (mbt_mat_list_obj*)mb_list;
  mbcv_mat* h = mbcv_mbt_mat_unwrap(mb_mat);
  if (p->handle && h) mbcv_mat_array_push(p->handle, h);
}

void mbcv_mbt_mat_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_mat_list_obj* p = (mbt_mat_list_obj*)mb_list;
  if (p->handle) {
    mbcv_mat_array_delete(p->handle);
    p->handle = NULL;
  }
}

mbcv_mat_array* mbcv_mbt_mat_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_mat_list_obj*)mb_list)->handle;
}

typedef struct mbt_int_list_obj {
  mbcv_int_array* handle;
} mbt_int_list_obj;

static void mbt_int_list_finalizer(void* obj) {
  mbt_int_list_obj* p = (mbt_int_list_obj*)obj;
  if (p && p->handle) {
    mbcv_int_array_delete(p->handle);
    p->handle = NULL;
  }
}

void* mbcv_mbt_int_list_new(void) {
  mbt_int_list_obj* obj = (mbt_int_list_obj*)mbt_ext_alloc(mbt_int_list_finalizer, sizeof(mbt_int_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_int_array_new();
  return (void*)obj;
}

void mbcv_mbt_int_list_push(void* mb_list, int32_t value) {
  if (!mb_list) return;
  mbt_int_list_obj* p = (mbt_int_list_obj*)mb_list;
  if (p->handle) mbcv_int_array_push(p->handle, value);
}

void mbcv_mbt_int_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_int_list_obj* p = (mbt_int_list_obj*)mb_list;
  if (p->handle) {
    mbcv_int_array_delete(p->handle);
    p->handle = NULL;
  }
}

mbcv_int_array* mbcv_mbt_int_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_int_list_obj*)mb_list)->handle;
}

typedef struct mbt_float_list_obj {
  mbcv_float_array* handle;
} mbt_float_list_obj;

static void mbt_float_list_finalizer(void* obj) {
  mbt_float_list_obj* p = (mbt_float_list_obj*)obj;
  if (p && p->handle) {
    mbcv_float_array_delete(p->handle);
    p->handle = NULL;
  }
}

void* mbcv_mbt_float_list_new(void) {
  mbt_float_list_obj* obj = (mbt_float_list_obj*)mbt_ext_alloc(mbt_float_list_finalizer, sizeof(mbt_float_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_float_array_new();
  return (void*)obj;
}

void mbcv_mbt_float_list_push(void* mb_list, float value) {
  if (!mb_list) return;
  mbt_float_list_obj* p = (mbt_float_list_obj*)mb_list;
  if (p->handle) mbcv_float_array_push(p->handle, value);
}

void mbcv_mbt_float_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_float_list_obj* p = (mbt_float_list_obj*)mb_list;
  if (p->handle) {
    mbcv_float_array_delete(p->handle);
    p->handle = NULL;
  }
}

mbcv_float_array* mbcv_mbt_float_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_float_list_obj*)mb_list)->handle;
}

typedef struct mbt_kp_list_obj { mbcv_keypoint_array* handle; } mbt_kp_list_obj;
static void mbt_kp_list_finalizer(void* obj) {
  mbt_kp_list_obj* p = (mbt_kp_list_obj*)obj;
  if (p && p->handle) { mbcv_keypoint_array_delete(p->handle); p->handle = NULL; }
}
void* mbcv_mbt_keypoint_list_new(void) {
  mbt_kp_list_obj* obj = (mbt_kp_list_obj*)mbt_ext_alloc(mbt_kp_list_finalizer, sizeof(mbt_kp_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_keypoint_array_new();
  return (void*)obj;
}
void mbcv_mbt_keypoint_list_push(void* mb_list, double x, double y, double size, double angle, double response, int32_t octave, int32_t class_id) {
  if (!mb_list) return;
  mbt_kp_list_obj* p = (mbt_kp_list_obj*)mb_list;
  if (p->handle) mbcv_keypoint_array_push(p->handle, x, y, size, angle, response, octave, class_id);
}
void mbcv_mbt_keypoint_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_kp_list_obj* p = (mbt_kp_list_obj*)mb_list;
  if (p->handle) { mbcv_keypoint_array_delete(p->handle); p->handle = NULL; }
}
mbcv_keypoint_array* mbcv_mbt_keypoint_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_kp_list_obj*)mb_list)->handle;
}

typedef struct mbt_point_list_obj { mbcv_point_array* handle; } mbt_point_list_obj;
static void mbt_point_list_finalizer(void* obj) {
  mbt_point_list_obj* p = (mbt_point_list_obj*)obj;
  if (p && p->handle) { mbcv_point_array_delete(p->handle); p->handle = NULL; }
}
void* mbcv_mbt_point_list_new(void) {
  mbt_point_list_obj* obj = (mbt_point_list_obj*)mbt_ext_alloc(mbt_point_list_finalizer, sizeof(mbt_point_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_point_array_new();
  return (void*)obj;
}
void mbcv_mbt_point_list_push(void* mb_list, int32_t x, int32_t y) {
  if (!mb_list) return;
  mbt_point_list_obj* p = (mbt_point_list_obj*)mb_list;
  if (p->handle) mbcv_point_array_push(p->handle, x, y);
}
void mbcv_mbt_point_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_point_list_obj* p = (mbt_point_list_obj*)mb_list;
  if (p->handle) { mbcv_point_array_delete(p->handle); p->handle = NULL; }
}
mbcv_point_array* mbcv_mbt_point_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_point_list_obj*)mb_list)->handle;
}

typedef struct mbt_contours_list_obj { mbcv_contours_array* handle; } mbt_contours_list_obj;
static void mbt_contours_list_finalizer(void* obj) {
  mbt_contours_list_obj* p = (mbt_contours_list_obj*)obj;
  if (p && p->handle) { mbcv_contours_array_delete(p->handle); p->handle = NULL; }
}
void* mbcv_mbt_contours_list_new(void) {
  mbt_contours_list_obj* obj = (mbt_contours_list_obj*)mbt_ext_alloc(mbt_contours_list_finalizer, sizeof(mbt_contours_list_obj));
  if (!obj) return NULL;
  obj->handle = mbcv_contours_array_new();
  return (void*)obj;
}
void mbcv_mbt_contours_list_begin(void* mb_list) {
  if (!mb_list) return;
  mbt_contours_list_obj* p = (mbt_contours_list_obj*)mb_list;
  if (p->handle) mbcv_contours_array_begin(p->handle);
}
void mbcv_mbt_contours_list_push_point(void* mb_list, int32_t x, int32_t y) {
  if (!mb_list) return;
  mbt_contours_list_obj* p = (mbt_contours_list_obj*)mb_list;
  if (p->handle) mbcv_contours_array_push_point(p->handle, x, y);
}
void mbcv_mbt_contours_list_delete(void* mb_list) {
  if (!mb_list) return;
  mbt_contours_list_obj* p = (mbt_contours_list_obj*)mb_list;
  if (p->handle) { mbcv_contours_array_delete(p->handle); p->handle = NULL; }
}
mbcv_contours_array* mbcv_mbt_contours_list_unwrap(void* mb_list) {
  if (!mb_list) return NULL;
  return ((mbt_contours_list_obj*)mb_list)->handle;
}

/* ---------- 调用信封（RawResult） ---------- */

typedef union mbt_payload {
  uint64_t u64;
  int64_t i64;
  double f64;
  void* ptr;
} mbt_payload;

typedef struct mbt_slot {
  int32_t kind;
  size_t len;
  mbt_payload as;
} mbt_slot;

typedef struct mbt_obj_ref {
  void* handle;
  void (*deleter)(void*);
} mbt_obj_ref;

struct mbt_result {
  int32_t status;
  mbcv_error err;
  mbt_slot slots[MBT_MAX_SLOTS];
};

typedef struct mbt_res_obj {
  mbt_result* r;
} mbt_res_obj;

static mbt_result* mbt_res_get(void* mb_res) {
  if (!mb_res) return NULL;
  return ((mbt_res_obj*)mb_res)->r;
}

mbt_result* mbt_result_new(void) {
  return (mbt_result*)calloc(1, sizeof(mbt_result));
}

mbcv_error* mbt_result_err(mbt_result* r) {
  return r ? &r->err : NULL;
}

void mbt_result_mark_failed(mbt_result* r) {
  if (r) r->status = 1;
}

void mbt_result_set_error(mbt_result* r, int32_t code, const char* message) {
  if (!r) return;
  r->status = 1;
  if (r->err.message) {
    free(r->err.message);
    r->err.message = NULL;
  }
  if (r->err.func) {
    free(r->err.func);
    r->err.func = NULL;
  }
  r->err.code = code;
  r->err.message = mbt_dup_cstr(message ? message : "unknown error");
  r->err.func = NULL;
}

static void mbt_slot_release(mbt_slot* s) {
  switch (s->kind) {
    case MBT_KIND_MAT:
      if (s->as.ptr) mbcv_mat_delete((mbcv_mat*)s->as.ptr);
      break;
    case MBT_KIND_MAT_ARRAY:
      if (s->as.ptr) mbcv_mat_array_delete((mbcv_mat_array*)s->as.ptr);
      break;
    case MBT_KIND_BYTES:
    case MBT_KIND_STRING:
    case MBT_KIND_F64_ARRAY:
      free(s->as.ptr);
      break;
    case MBT_KIND_KEYPOINT_ARRAY:
      if (s->as.ptr) mbcv_keypoint_array_delete((mbcv_keypoint_array*)s->as.ptr);
      break;
    case MBT_KIND_POINT_ARRAY:
      if (s->as.ptr) mbcv_point_array_delete((mbcv_point_array*)s->as.ptr);
      break;
    case MBT_KIND_CONTOURS_ARRAY:
      if (s->as.ptr) mbcv_contours_array_delete((mbcv_contours_array*)s->as.ptr);
      break;
    case MBT_KIND_OBJECT: {
      mbt_obj_ref* o = (mbt_obj_ref*)s->as.ptr;
      if (o) { if (o->handle && o->deleter) o->deleter(o->handle); free(o); }
      break;
    }
    default:
      break;
  }
  s->kind = MBT_KIND_EMPTY;
  s->len = 0;
  s->as.ptr = NULL;
}

static void mbt_result_free(mbt_result* r) {
  if (!r) return;
  for (int i = 0; i < MBT_MAX_SLOTS; ++i) mbt_slot_release(&r->slots[i]);
  mbcv_error_free(&r->err);
  free(r);
}

static void mbt_res_finalizer(void* obj) {
  mbt_res_obj* p = (mbt_res_obj*)obj;
  if (p && p->r) {
    mbt_result_free(p->r);
    p->r = NULL;
  }
}

void* mbt_result_wrap(mbt_result* r) {
  mbt_res_obj* obj = (mbt_res_obj*)mbt_ext_alloc(mbt_res_finalizer, sizeof(mbt_res_obj));
  if (!obj) {
    mbt_result_free(r);
    return NULL;
  }
  obj->r = r;
  return (void*)obj;
}

void mbt_result_put_mat(mbt_result* r, int32_t slot, mbcv_mat* handle) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_MAT;
  r->slots[slot].as.ptr = handle;
  r->slots[slot].len = 0;
}

void mbt_result_put_i64(mbt_result* r, int32_t slot, int64_t value) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_I64;
  r->slots[slot].as.i64 = value;
  r->slots[slot].len = 0;
}

void mbt_result_put_f64(mbt_result* r, int32_t slot, double value) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_F64;
  r->slots[slot].as.f64 = value;
  r->slots[slot].len = 0;
}

void mbt_result_put_bytes(mbt_result* r, int32_t slot, uint8_t* data, size_t len) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_BYTES;
  r->slots[slot].as.ptr = data;
  r->slots[slot].len = len;
}

void mbt_result_put_string(mbt_result* r, int32_t slot, char* data, size_t len) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_STRING;
  r->slots[slot].as.ptr = data;
  r->slots[slot].len = len;
}

typedef struct mbt_class_obj { void* handle; void (*deleter)(void*); } mbt_class_obj;
static void mbt_class_finalizer(void* obj) {
  mbt_class_obj* p = (mbt_class_obj*)obj;
  if (p && p->handle && p->deleter) { p->deleter(p->handle); p->handle = NULL; }
}
void* mbcv_mbt_class_unwrap(void* mb_obj) { return mb_obj ? ((mbt_class_obj*)mb_obj)->handle : NULL; }
void mbt_result_put_object(mbt_result* r, int32_t slot, void* handle, void (*deleter)(void*)) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  mbt_obj_ref* o = (mbt_obj_ref*)malloc(sizeof(mbt_obj_ref));
  if (o) { o->handle = handle; o->deleter = deleter; }
  r->slots[slot].kind = MBT_KIND_OBJECT; r->slots[slot].as.ptr = o; r->slots[slot].len = 0;
}
void* mbcv_mbt_result_take_object(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return NULL;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_OBJECT || !s->as.ptr) return NULL;
  mbt_obj_ref* o = (mbt_obj_ref*)s->as.ptr;
  void* handle = o->handle; void (*deleter)(void*) = o->deleter; free(o);
  s->kind = MBT_KIND_EMPTY; s->as.ptr = NULL; s->len = 0;
  mbt_class_obj* obj = (mbt_class_obj*)mbt_ext_alloc(mbt_class_finalizer, sizeof(mbt_class_obj));
  if (!obj) return NULL;
  obj->handle = handle; obj->deleter = deleter; return (void*)obj;
}

void mbt_result_put_keypoint_array(mbt_result* r, int32_t slot, mbcv_keypoint_array* arr) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_KEYPOINT_ARRAY;
  r->slots[slot].as.ptr = arr;
  r->slots[slot].len = mbcv_keypoint_array_len(arr);
}

double mbcv_mbt_result_keypoint_field(void* mb_res, int32_t slot, int32_t index, int32_t field) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || index < 0) return 0.0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_KEYPOINT_ARRAY || !s->as.ptr) return 0.0;
  double x = 0, y = 0, size = 0, angle = 0, response = 0;
  int32_t octave = 0, class_id = 0;
  mbcv_keypoint_array_get((const mbcv_keypoint_array*)s->as.ptr, (size_t)index, &x, &y, &size, &angle, &response, &octave, &class_id);
  switch (field) {
    case 0: return x;
    case 1: return y;
    case 2: return size;
    case 3: return angle;
    case 4: return response;
    case 5: return (double)octave;
    default: return (double)class_id;
  }
}

void mbt_result_put_point_array(mbt_result* r, int32_t slot, mbcv_point_array* arr) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_POINT_ARRAY;
  r->slots[slot].as.ptr = arr;
  r->slots[slot].len = mbcv_point_array_len(arr);
}

void mbt_result_put_contours_array(mbt_result* r, int32_t slot, mbcv_contours_array* arr) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_CONTOURS_ARRAY;
  r->slots[slot].as.ptr = arr;
  r->slots[slot].len = mbcv_contours_array_len(arr);
}

int32_t mbcv_mbt_result_point_field(void* mb_res, int32_t slot, int32_t index, int32_t field) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || index < 0) return 0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_POINT_ARRAY || !s->as.ptr) return 0;
  int32_t x = 0, y = 0;
  mbcv_point_array_get((const mbcv_point_array*)s->as.ptr, (size_t)index, &x, &y);
  return field == 0 ? x : y;
}

int32_t mbcv_mbt_result_contour_len(void* mb_res, int32_t slot, int32_t contour) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || contour < 0) return 0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_CONTOURS_ARRAY || !s->as.ptr) return 0;
  return (int32_t)mbcv_contours_array_contour_len((const mbcv_contours_array*)s->as.ptr, (size_t)contour);
}

int32_t mbcv_mbt_result_contour_point_field(void* mb_res, int32_t slot, int32_t contour, int32_t index, int32_t field) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || contour < 0 || index < 0) return 0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_CONTOURS_ARRAY || !s->as.ptr) return 0;
  int32_t x = 0, y = 0;
  mbcv_contours_array_get((const mbcv_contours_array*)s->as.ptr, (size_t)contour, (size_t)index, &x, &y);
  return field == 0 ? x : y;
}

void mbt_result_put_f64_array(mbt_result* r, int32_t slot, const double* values, size_t count) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  double* copy = NULL;
  if (count > 0 && values) {
    copy = (double*)malloc(count * sizeof(double));
    if (copy) memcpy(copy, values, count * sizeof(double));
  }
  r->slots[slot].kind = MBT_KIND_F64_ARRAY;
  r->slots[slot].as.ptr = copy;
  r->slots[slot].len = count;
}

void mbt_result_put_mat_array(mbt_result* r, int32_t slot, mbcv_mat_array* arr) {
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return;
  mbt_slot_release(&r->slots[slot]);
  r->slots[slot].kind = MBT_KIND_MAT_ARRAY;
  r->slots[slot].as.ptr = arr;
  r->slots[slot].len = mbcv_mat_array_len(arr);
}

/* ---------- RawResult 访问器 ---------- */

int32_t mbcv_mbt_result_status(void* mb_res) {
  mbt_result* r = mbt_res_get(mb_res);
  return r ? r->status : 1;
}

int32_t mbcv_mbt_result_err_code(void* mb_res) {
  mbt_result* r = mbt_res_get(mb_res);
  return r ? r->err.code : -1;
}

void* mbcv_mbt_result_err_message(void* mb_res) {
  mbt_result* r = mbt_res_get(mb_res);
  const char* msg = "";
  if (r && r->err.message && r->err.message[0]) {
    msg = r->err.message;
  } else if (r && r->status != 0) {
    msg = "unknown error";
  }
  return mbt_make_moonbit_string_from_utf8(msg, strlen(msg));
}

void* mbcv_mbt_result_err_func(void* mb_res) {
  mbt_result* r = mbt_res_get(mb_res);
  const char* fn = (r && r->err.func) ? r->err.func : "";
  return mbt_make_moonbit_string_from_utf8(fn, strlen(fn));
}

int32_t mbcv_mbt_result_kind(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return -1;
  return r->slots[slot].kind;
}

int32_t mbcv_mbt_result_len(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return 0;
  return (int32_t)r->slots[slot].len;
}

double mbcv_mbt_result_f64_array_at(void* mb_res, int32_t slot, int32_t index) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || index < 0) return 0.0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_F64_ARRAY || !s->as.ptr || (size_t)index >= s->len) return 0.0;
  return ((const double*)s->as.ptr)[index];
}

void* mbcv_mbt_result_array_take(void* mb_res, int32_t slot, int32_t index) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS || index < 0) return NULL;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_MAT_ARRAY || !s->as.ptr) return NULL;
  mbcv_mat* h = mbcv_mat_array_take((mbcv_mat_array*)s->as.ptr, (size_t)index);
  if (!h) return NULL;
  return mbcv_mbt_mat_wrap(h);
}

void* mbcv_mbt_result_take_mat(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return NULL;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_MAT) return NULL;
  mbcv_mat* h = (mbcv_mat*)s->as.ptr;
  s->kind = MBT_KIND_EMPTY;
  s->as.ptr = NULL;
  s->len = 0;
  return mbcv_mbt_mat_wrap(h);
}

void* mbcv_mbt_result_take_bytes(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return NULL;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_BYTES) return NULL;

  const int32_t n = (int32_t)s->len;
  moonbit_bytes_t b = moonbit_make_bytes(n, 0);
  if (n > 0 && s->as.ptr) memcpy((void*)b, s->as.ptr, (size_t)n);

  mbt_slot_release(s);
  return (void*)b;
}

int64_t mbcv_mbt_result_take_i64(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return 0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_I64) return 0;
  int64_t v = s->as.i64;
  mbt_slot_release(s);
  return v;
}

double mbcv_mbt_result_take_f64(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return 0.0;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_F64) return 0.0;
  double v = s->as.f64;
  mbt_slot_release(s);
  return v;
}

void* mbcv_mbt_result_take_string(void* mb_res, int32_t slot) {
  mbt_result* r = mbt_res_get(mb_res);
  if (!r || slot < 0 || slot >= MBT_MAX_SLOTS) return NULL;
  mbt_slot* s = &r->slots[slot];
  if (s->kind != MBT_KIND_STRING) return NULL;
  char* p = (char*)s->as.ptr;
  const size_t n = s->len;
  void* out = mbt_make_moonbit_string_from_utf8(p ? p : "", n);
  free(p);
  s->kind = MBT_KIND_EMPTY; s->as.ptr = NULL; s->len = 0;
  return out;
}

void mbcv_mbt_result_delete(void* mb_res) {
  if (!mb_res) return;
  mbt_res_obj* p = (mbt_res_obj*)mb_res;
  if (p->r) {
    mbt_result_free(p->r);
    p->r = NULL;
  }
}
