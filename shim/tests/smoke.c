#include "mbcv.h"

#include <stdio.h>
#include <string.h>

#define CHECK(cond)                                                          \
  do {                                                                       \
    if (!(cond)) {                                                           \
      fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);       \
      return 1;                                                              \
    }                                                                        \
  } while (0)

int main(void) {
  CHECK(mbcv_abi_version() == MBCV_ABI_VERSION);
  CHECK(mbcv_opencv_version() != NULL && mbcv_opencv_version()[0] != '\0');
  printf("mbcv ABI %u, OpenCV %s\n", (unsigned)mbcv_abi_version(), mbcv_opencv_version());

  mbcv_error err = {0};
  mbcv_mat* m = NULL;
  unsigned char data[12] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12};

  /* OpenCV 5: CV_CN_SHIFT = 5, CV_8UC3 = CV_MAKETYPE(CV_8U, 3) = 2 << 5 = 64 */
  CHECK(mbcv_mat_from_bytes(2, 2, 64, data, sizeof(data), &m, &err) == 0);
  CHECK(mbcv_mat_rows(m) == 2);
  CHECK(mbcv_mat_cols(m) == 2);
  CHECK(mbcv_mat_channels(m) == 3);
  CHECK(mbcv_mat_type(m) == 64);
  CHECK(mbcv_mat_byte_len(m) == sizeof(data));

  unsigned char buf[12] = {0};
  CHECK(mbcv_mat_copy_to(m, buf, sizeof(buf), &err) == 0);
  CHECK(memcmp(buf, data, sizeof(data)) == 0);

  /* imwrite / imread 往返（UTF-8 路径，显式长度） */
  const char* path = "_mbcv_smoke.png";
  CHECK(mbcv_imgcodecs_imwrite((const uint8_t*)path, strlen(path), m, NULL, &err) == 0);

  mbcv_mat* back = NULL;
  CHECK(mbcv_imgcodecs_imread((const uint8_t*)path, strlen(path), 1 /* IMREAD_COLOR */, &back, &err) == 0);
  CHECK(mbcv_mat_rows(back) == 2);
  CHECK(mbcv_mat_cols(back) == 2);
  CHECK(mbcv_mat_channels(back) == 3);
  unsigned char buf2[12] = {0};
  CHECK(mbcv_mat_copy_to(back, buf2, sizeof(buf2), &err) == 0);
  CHECK(memcmp(buf2, data, sizeof(data)) == 0);

  /* 错误路径：不存在的文件；out 必须被置 NULL，err 必须有消息 */
  mbcv_mat* missing = (mbcv_mat*)0x1;
  mbcv_error err2 = {0};
  const char* no_such = "no_such_file.png";
  CHECK(mbcv_imgcodecs_imread((const uint8_t*)no_such, strlen(no_such), 1, &missing, &err2) != 0);
  CHECK(missing == NULL);
  CHECK(err2.message != NULL && err2.message[0] != '\0');
  mbcv_error_free(&err2);

  /* 错误路径：缓冲长度不匹配 */
  mbcv_error err3 = {0};
  mbcv_mat* bad = (mbcv_mat*)0x1;
  CHECK(mbcv_mat_from_bytes(2, 2, 64, data, 3, &bad, &err3) != 0);
  CHECK(bad == NULL);
  CHECK(err3.message != NULL && err3.message[0] != '\0');
  mbcv_error_free(&err3);

  /* Point / contours 容器 ABI 与 empty Mat */
  mbcv_point_array* pa = mbcv_point_array_new();
  mbcv_point_array_push(pa, 1, 2);
  mbcv_point_array_push(pa, 3, 4);
  CHECK(mbcv_point_array_len(pa) == 2);
  int32_t px = 0, py = 0;
  mbcv_point_array_get(pa, 1, &px, &py);
  CHECK(px == 3 && py == 4);
  mbcv_point_array_delete(pa);

  mbcv_contours_array* ca = mbcv_contours_array_new();
  mbcv_contours_array_begin(ca);
  mbcv_contours_array_push_point(ca, 10, 20);
  mbcv_contours_array_begin(ca);
  mbcv_contours_array_push_point(ca, 30, 40);
  mbcv_contours_array_push_point(ca, 50, 60);
  CHECK(mbcv_contours_array_len(ca) == 2);
  CHECK(mbcv_contours_array_contour_len(ca, 0) == 1);
  CHECK(mbcv_contours_array_contour_len(ca, 1) == 2);
  mbcv_contours_array_get(ca, 1, 1, &px, &py);
  CHECK(px == 50 && py == 60);
  mbcv_contours_array_delete(ca);

  mbcv_mat* empty = mbcv_mat_empty();
  CHECK(mbcv_mat_rows(empty) == 0 && mbcv_mat_cols(empty) == 0);
  mbcv_mat_delete(empty);

  /* clone / release */
  mbcv_mat* copy = NULL;
  CHECK(mbcv_mat_clone(m, &copy, &err) == 0);
  CHECK(mbcv_mat_byte_len(copy) == sizeof(data));
  mbcv_mat_release(m);
  CHECK(mbcv_mat_rows(m) == 0 && mbcv_mat_cols(m) == 0);
  CHECK(mbcv_mat_rows(copy) == 2);

  mbcv_mat_delete(copy);
  mbcv_mat_delete(back);
  mbcv_mat_delete(m);

  printf("mbcv smoke OK\n");
  return 0;
}
