#ifndef MBCV_H
#define MBCV_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MBCV_ABI_VERSION 1

uint32_t mbcv_abi_version(void);
const char* mbcv_opencv_version(void);

typedef struct mbcv_mat mbcv_mat;

typedef struct mbcv_error {
  int32_t code;    /* cv::Error::Code；-1 = 非 OpenCV 异常 */
  char* message;   /* 堆分配，NUL 结尾，可为 NULL */
  char* func;      /* 堆分配，可为 NULL */
} mbcv_error;

void mbcv_error_free(mbcv_error* err);
void mbcv_mat_delete(mbcv_mat* mat);
/* 创建空 Mat 句柄（用于可选 Mat 参数的 None 语义）。 */
mbcv_mat* mbcv_mat_empty(void);

/* Mat 数组容器（用于 vector<Mat> 输入/输出，如 split / findContours / merge） */
typedef struct mbcv_mat_array mbcv_mat_array;

size_t mbcv_mat_array_len(const mbcv_mat_array* arr);
/* 转移第 index 个元素的所有权（调用方负责 mbcv_mat_delete），原槽位置空。 */
mbcv_mat* mbcv_mat_array_take(mbcv_mat_array* arr, size_t index);
void mbcv_mat_array_delete(mbcv_mat_array* arr);
mbcv_mat_array* mbcv_mat_array_new(void);
/* 输入用：复制 cv::Mat 头（引用计数 +1，不拷贝像素）。 */
void mbcv_mat_array_push(mbcv_mat_array* arr, const mbcv_mat* mat);

/* int 数组容器（用于 vector<int> 参数，如 imwrite/imencode 的 params） */
typedef struct mbcv_int_array mbcv_int_array;

mbcv_int_array* mbcv_int_array_new(void);
void mbcv_int_array_push(mbcv_int_array* arr, int32_t value);
void mbcv_int_array_delete(mbcv_int_array* arr);

/* float 数组容器（用于 vector<float> 参数，如 calcHist 的 ranges） */
typedef struct mbcv_float_array mbcv_float_array;
mbcv_float_array* mbcv_float_array_new(void);
void mbcv_float_array_push(mbcv_float_array* arr, float value);
void mbcv_float_array_delete(mbcv_float_array* arr);

/* Point 数组容器（vector<Point> 输入/输出） */
typedef struct mbcv_point_array mbcv_point_array;
mbcv_point_array* mbcv_point_array_new(void);
void mbcv_point_array_push(mbcv_point_array* arr, int32_t x, int32_t y);
size_t mbcv_point_array_len(const mbcv_point_array* arr);
void mbcv_point_array_get(const mbcv_point_array* arr, size_t index, int32_t* out_x, int32_t* out_y);
void mbcv_point_array_delete(mbcv_point_array* arr);

/* 轮廓数组容器（vector<vector<Point>> 输入/输出） */
typedef struct mbcv_contours_array mbcv_contours_array;
mbcv_contours_array* mbcv_contours_array_new(void);
void mbcv_contours_array_begin(mbcv_contours_array* arr);
void mbcv_contours_array_push_point(mbcv_contours_array* arr, int32_t x, int32_t y);
size_t mbcv_contours_array_len(const mbcv_contours_array* arr);
size_t mbcv_contours_array_contour_len(const mbcv_contours_array* arr, size_t contour);
void mbcv_contours_array_get(const mbcv_contours_array* arr, size_t contour, size_t index, int32_t* out_x, int32_t* out_y);
void mbcv_contours_array_delete(mbcv_contours_array* arr);

/* 查询类接口不失败；空句柄防御性返回 0 */
int32_t mbcv_mat_rows(const mbcv_mat* mat);
int32_t mbcv_mat_cols(const mbcv_mat* mat);
int32_t mbcv_mat_channels(const mbcv_mat* mat);
int32_t mbcv_mat_type(const mbcv_mat* mat);
size_t mbcv_mat_byte_len(const mbcv_mat* mat);
void mbcv_mat_release(mbcv_mat* mat);

/* 可能失败：返回 0 成功；非 0 失败并填充 err，且所有 out 置 NULL */
int32_t mbcv_mat_new(int32_t rows, int32_t cols, int32_t type,
                     mbcv_mat** out, mbcv_error* err);
int32_t mbcv_mat_zeros(int32_t rows, int32_t cols, int32_t type,
                       mbcv_mat** out, mbcv_error* err);
int32_t mbcv_mat_from_bytes(int32_t rows, int32_t cols, int32_t type,
                             const uint8_t* data, size_t len,
                             mbcv_mat** out, mbcv_error* err);
int32_t mbcv_mat_copy_to(const mbcv_mat* mat, uint8_t* dst, size_t len,
                         mbcv_error* err);
int32_t mbcv_mat_clone(const mbcv_mat* mat, mbcv_mat** out, mbcv_error* err);
/* 裁剪 ROI（深拷贝）：src 坐标 (x, y) 起 width x height 区域的副本。 */
int32_t mbcv_mat_roi(const mbcv_mat* mat, int32_t x, int32_t y, int32_t width, int32_t height,
                     mbcv_mat** out, mbcv_error* err);
/* 零拷贝视图：不拷贝 data，Mat 直接引用该缓冲；owner_release 在 release/销毁时调用。 */
int32_t mbcv_mat_from_bytes_borrowed(int32_t rows, int32_t cols, int32_t type,
                                     const uint8_t* data, size_t len,
                                     void (*owner_release)(void*), void* owner_ctx,
                                     mbcv_mat** out, mbcv_error* err);

/* features：KeyPoint 数组容器（vector<KeyPoint> 输出，SIFT/ORB detectAndCompute） */
typedef struct mbcv_keypoint_array mbcv_keypoint_array;
mbcv_keypoint_array* mbcv_keypoint_array_new(void);
void mbcv_keypoint_array_push(mbcv_keypoint_array* arr, double x, double y, double size, double angle,
                              double response, int32_t octave, int32_t class_id);
size_t mbcv_keypoint_array_len(const mbcv_keypoint_array* arr);
void mbcv_keypoint_array_get(const mbcv_keypoint_array* arr, size_t index, double* out_x, double* out_y,
                             double* out_size, double* out_angle, double* out_response,
                             int32_t* out_octave, int32_t* out_class_id);
void mbcv_keypoint_array_delete(mbcv_keypoint_array* arr);

/* imgcodecs：路径为 UTF-8 + 显式长度，不要求 NUL 结尾 */
int32_t mbcv_imgcodecs_imread(const uint8_t* path, size_t path_len, int32_t flags,
                              mbcv_mat** out, mbcv_error* err);
int32_t mbcv_imgcodecs_imwrite(const uint8_t* path, size_t path_len,
                               const mbcv_mat* img, const mbcv_int_array* params,
                               mbcv_error* err);
int32_t mbcv_imgcodecs_imencode(const uint8_t* ext, size_t ext_len, const mbcv_mat* img,
                                const mbcv_int_array* params,
                                uint8_t** out_buf_data, size_t* out_buf_len,
                                mbcv_error* err);

#ifdef __cplusplus
}
#endif

#endif /* MBCV_H */
