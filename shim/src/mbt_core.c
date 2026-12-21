#include "mbcv_mbt.h"
#include "mbcv_mbt_support.h"

#include <limits.h>
#include <stdlib.h>

/* 无失败 getter：直接解包后调用纯 C ABI，不经过信封。 */
int32_t mbcv_mbt_mat_rows(void* mb_mat) {
  return mbcv_mat_rows(mbcv_mbt_mat_unwrap(mb_mat));
}

int32_t mbcv_mbt_mat_cols(void* mb_mat) {
  return mbcv_mat_cols(mbcv_mbt_mat_unwrap(mb_mat));
}

int32_t mbcv_mbt_mat_channels(void* mb_mat) {
  return mbcv_mat_channels(mbcv_mbt_mat_unwrap(mb_mat));
}

int32_t mbcv_mbt_mat_type(void* mb_mat) {
  return mbcv_mat_type(mbcv_mbt_mat_unwrap(mb_mat));
}

int64_t mbcv_mbt_mat_byte_len(void* mb_mat) {
  return (int64_t)mbcv_mat_byte_len(mbcv_mbt_mat_unwrap(mb_mat));
}

int32_t mbcv_mbt_mat_is_empty(void* mb_mat) {
  mbcv_mat* h = mbcv_mbt_mat_unwrap(mb_mat);
  if (!h) return 1;
  return (mbcv_mat_rows(h) == 0 || mbcv_mat_cols(h) == 0) ? 1 : 0;
}

void mbcv_mbt_mat_release(void* mb_mat) {
  mbcv_mat_release(mbcv_mbt_mat_unwrap(mb_mat));
}

void* mbcv_mbt_mat_empty(void) {
  return mbcv_mbt_mat_wrap(mbcv_mat_empty());
}

/* 可能失败的 Mat 操作：统一返回 RawResult。 */
void* mbcv_mbt_core_mat_new(int32_t rows, int32_t cols, int32_t type) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* out = NULL;
  if (mbcv_mat_new(rows, cols, type, &out, mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_core_mat_zeros(int32_t rows, int32_t cols, int32_t type) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* out = NULL;
  if (mbcv_mat_zeros(rows, cols, type, &out, mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_core_mat_from_bytes(int32_t rows, int32_t cols, int32_t type,
                                    const uint8_t* data, int32_t len) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* out = NULL;
  if (len < 0) {
    mbt_result_set_error(r, -1, "from_bytes: negative buffer length");
    return mbt_result_wrap(r);
  }
  if (mbcv_mat_from_bytes(rows, cols, type, data, (size_t)len, &out, mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_core_mat_clone(void* mb_mat) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* out = NULL;
  if (mbcv_mat_clone(mbcv_mbt_mat_unwrap(mb_mat), &out, mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_core_mat_roi(void* mb_mat, int32_t x, int32_t y, int32_t width, int32_t height) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* out = NULL;
  if (mbcv_mat_roi(mbcv_mbt_mat_unwrap(mb_mat), x, y, width, height, &out, mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_mat(r, 0, out);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_core_mat_to_bytes(void* mb_mat) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* h = mbcv_mbt_mat_unwrap(mb_mat);
  if (!h) {
    mbt_result_set_error(r, -1, "to_bytes: null Mat handle");
    return mbt_result_wrap(r);
  }

  const size_t n = mbcv_mat_byte_len(h);
  if (n > (size_t)INT32_MAX) {
    mbt_result_set_error(r, -1, "to_bytes: Mat data too large for MoonBit Bytes");
    return mbt_result_wrap(r);
  }

  uint8_t* buf = NULL;
  if (n > 0) {
    buf = (uint8_t*)malloc(n);
    if (!buf) {
      mbt_result_set_error(r, -1, "to_bytes: out of memory");
      return mbt_result_wrap(r);
    }
  }

  if (mbcv_mat_copy_to(h, buf, n, mbt_result_err(r)) != 0) {
    free(buf);
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }

  mbt_result_put_bytes(r, 0, buf, n);
  return mbt_result_wrap(r);
}
