#ifndef MBCV_MBT_SUPPORT_H
#define MBCV_MBT_SUPPORT_H

#include "mbcv.h"

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MBT_MAX_SLOTS 8

/* 输出槽类型（必须与 cv/ffi.mbt 中的 KIND_* 保持一致） */
enum mbt_kind {
  MBT_KIND_EMPTY = 0,
  MBT_KIND_MAT = 1,
  MBT_KIND_MAT_ARRAY = 2,
  MBT_KIND_BYTES = 3,
  MBT_KIND_STRING = 4,
  MBT_KIND_I64 = 5,
  MBT_KIND_F64 = 6,
  MBT_KIND_F64_ARRAY = 7,
  MBT_KIND_KEYPOINT_ARRAY = 8,
  MBT_KIND_OBJECT = 9,
  MBT_KIND_POINT_ARRAY = 10,
  MBT_KIND_CONTOURS_ARRAY = 11
};

typedef struct mbt_result mbt_result;

/* —— C 适配器使用的信封构造 API —— */
mbt_result* mbt_result_new(void);
mbcv_error* mbt_result_err(mbt_result* r);
void mbt_result_mark_failed(mbt_result* r);
void mbt_result_set_error(mbt_result* r, int32_t code, const char* message);
void* mbt_result_wrap(mbt_result* r);

void mbt_result_put_mat(mbt_result* r, int32_t slot, mbcv_mat* handle);
/* 零拷贝视图适配器：Mat 引用 MoonBit Bytes 缓冲并持有其引用，直到 Mat release/销毁。 */
void* mbcv_mbt_core_mat_from_bytes_view(int32_t rows, int32_t cols, int32_t type, void* mb_bytes, int32_t len);
void mbt_result_put_i64(mbt_result* r, int32_t slot, int64_t value);
void mbt_result_put_f64(mbt_result* r, int32_t slot, double value);
void mbt_result_put_bytes(mbt_result* r, int32_t slot, uint8_t* data, size_t len);
void mbt_result_put_string(mbt_result* r, int32_t slot, char* data, size_t len);
void mbt_result_put_mat_array(mbt_result* r, int32_t slot, mbcv_mat_array* arr);
void mbt_result_put_f64_array(mbt_result* r, int32_t slot, const double* values, size_t count);

/* 输入容器：MoonBit 外部对象 <-> C++ vector 容器句柄 */
void* mbcv_mbt_mat_list_new(void);
void mbcv_mbt_mat_list_push(void* mb_list, void* mb_mat);
void mbcv_mbt_mat_list_delete(void* mb_list);
mbcv_mat_array* mbcv_mbt_mat_list_unwrap(void* mb_list);
void* mbcv_mbt_int_list_new(void);
void mbcv_mbt_int_list_push(void* mb_list, int32_t value);
void mbcv_mbt_int_list_delete(void* mb_list);
mbcv_int_array* mbcv_mbt_int_list_unwrap(void* mb_list);
void* mbcv_mbt_float_list_new(void);
void mbcv_mbt_float_list_push(void* mb_list, float value);
void mbcv_mbt_float_list_delete(void* mb_list);
mbcv_float_array* mbcv_mbt_float_list_unwrap(void* mb_list);
void* mbcv_mbt_keypoint_list_new(void);
void mbcv_mbt_keypoint_list_push(void* mb_list, double x, double y, double size, double angle, double response, int32_t octave, int32_t class_id);
void mbcv_mbt_keypoint_list_delete(void* mb_list);
mbcv_keypoint_array* mbcv_mbt_keypoint_list_unwrap(void* mb_list);
void* mbcv_mbt_point_list_new(void);
void mbcv_mbt_point_list_push(void* mb_list, int32_t x, int32_t y);
void mbcv_mbt_point_list_delete(void* mb_list);
mbcv_point_array* mbcv_mbt_point_list_unwrap(void* mb_list);
void* mbcv_mbt_contours_list_new(void);
void mbcv_mbt_contours_list_begin(void* mb_list);
void mbcv_mbt_contours_list_push_point(void* mb_list, int32_t x, int32_t y);
void mbcv_mbt_contours_list_delete(void* mb_list);
mbcv_contours_array* mbcv_mbt_contours_list_unwrap(void* mb_list);

/* —— Mat 外部对象编解码（仅 C 适配器调用） —— */
void* mbcv_mbt_mat_wrap(mbcv_mat* handle);
mbcv_mat* mbcv_mbt_mat_unwrap(void* mb_mat);


/* KeyPoint / Point / Contours 数组槽 */
void mbt_result_put_keypoint_array(mbt_result* r, int32_t slot, mbcv_keypoint_array* arr);
void mbt_result_put_point_array(mbt_result* r, int32_t slot, mbcv_point_array* arr);
void mbt_result_put_contours_array(mbt_result* r, int32_t slot, mbcv_contours_array* arr);
void mbt_result_put_object(mbt_result* r, int32_t slot, void* handle, void (*deleter)(void*));
void* mbcv_mbt_result_take_object(void* mb_res, int32_t slot);
void* mbcv_mbt_class_unwrap(void* mb_obj);
double mbcv_mbt_result_keypoint_field(void* mb_res, int32_t slot, int32_t index, int32_t field);
int32_t mbcv_mbt_result_point_field(void* mb_res, int32_t slot, int32_t index, int32_t field);
int32_t mbcv_mbt_result_contour_len(void* mb_res, int32_t slot, int32_t contour);
int32_t mbcv_mbt_result_contour_point_field(void* mb_res, int32_t slot, int32_t contour, int32_t index, int32_t field);

/* 把 MoonBit String 转成新分配的 UTF-8 缓冲（调用方 free）；失败返回 NULL。 */
char* mbcv_mbt_string_to_utf8(void* mb_string, size_t* out_len);

/* —— RawResult 访问器（MoonBit extern "C" 直接绑定） —— */
int32_t mbcv_mbt_result_status(void* mb_res);
int32_t mbcv_mbt_result_err_code(void* mb_res);
void* mbcv_mbt_result_err_message(void* mb_res);
void* mbcv_mbt_result_err_func(void* mb_res);
int32_t mbcv_mbt_result_kind(void* mb_res, int32_t slot);
int32_t mbcv_mbt_result_len(void* mb_res, int32_t slot);
double mbcv_mbt_result_f64_array_at(void* mb_res, int32_t slot, int32_t index);
void* mbcv_mbt_result_array_take(void* mb_res, int32_t slot, int32_t index);
void* mbcv_mbt_result_take_mat(void* mb_res, int32_t slot);
void* mbcv_mbt_result_take_bytes(void* mb_res, int32_t slot);
void* mbcv_mbt_result_take_string(void* mb_res, int32_t slot);
int64_t mbcv_mbt_result_take_i64(void* mb_res, int32_t slot);
double mbcv_mbt_result_take_f64(void* mb_res, int32_t slot);
void mbcv_mbt_result_delete(void* mb_res);

#ifdef __cplusplus
}
#endif

#endif /* MBCV_MBT_SUPPORT_H */
