#ifndef MBCV_MBT_H
#define MBCV_MBT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * MoonBit 适配器入口（供 cv/sys.mbt 的 extern "C" 声明直接绑定）。
 * 参数中的 void* 一律是 MoonBit 外部对象/GC 值指针；返回的 void* 是
 * RawResult 外部对象或 Mat 外部对象（由 mbt_support.c 创建）。
 */

/* Mat 适配器：可能失败，返回 RawResult */
void* mbcv_mbt_core_mat_new(int32_t rows, int32_t cols, int32_t type);
void* mbcv_mbt_core_mat_zeros(int32_t rows, int32_t cols, int32_t type);
void* mbcv_mbt_core_mat_from_bytes(int32_t rows, int32_t cols, int32_t type,
                                    const uint8_t* data, int32_t len);
void* mbcv_mbt_core_mat_to_bytes(void* mb_mat);
void* mbcv_mbt_core_mat_clone(void* mb_mat);
void* mbcv_mbt_core_mat_roi(void* mb_mat, int32_t x, int32_t y, int32_t width, int32_t height);

/* Mat 无失败 getter：直接返回标量 */
int32_t mbcv_mbt_mat_rows(void* mb_mat);
int32_t mbcv_mbt_mat_cols(void* mb_mat);
int32_t mbcv_mbt_mat_channels(void* mb_mat);
int32_t mbcv_mbt_mat_type(void* mb_mat);
int64_t mbcv_mbt_mat_byte_len(void* mb_mat);
int32_t mbcv_mbt_mat_is_empty(void* mb_mat);
void mbcv_mbt_mat_release(void* mb_mat);
void* mbcv_mbt_mat_empty(void);


#ifdef __cplusplus
}
#endif

#endif /* MBCV_MBT_H */
