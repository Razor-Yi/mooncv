#include "mbcv_mbt_support.h"
#include "mbcv.h"

#include <stdlib.h>

void* mbcv_mbt_videoio_capture_new(void) {
  mbcv_video_capture* h = NULL;
  mbcv_error err = {0};
  if (mbcv_videoio_VideoCapture_new(&h, &err) != 0 || !h) {
    mbcv_error_free(&err);
  }
  return mbcv_mbt_video_capture_wrap(h);
}

void* mbcv_mbt_videoio_capture_open(void* mb_cap, void* mb_filename) {
  mbt_result* r = mbt_result_new();
  size_t filename_len = 0;
  char* filename = mbcv_mbt_string_to_utf8(mb_filename, &filename_len);
  if (!filename) {
    mbt_result_set_error(r, -1, "open: failed to convert filename to UTF-8");
    return mbt_result_wrap(r);
  }
  int32_t ok = 0;
  const int32_t rc = mbcv_videoio_VideoCapture_open(
      mbcv_mbt_video_capture_unwrap(mb_cap), (const uint8_t*)filename, filename_len, &ok,
      mbt_result_err(r));
  free(filename);
  if (rc != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_i64(r, 0, (int64_t)ok);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_videoio_capture_is_opened(void* mb_cap) {
  mbt_result* r = mbt_result_new();
  int32_t ok = 0;
  if (mbcv_videoio_VideoCapture_isOpened(mbcv_mbt_video_capture_unwrap(mb_cap), &ok,
                                         mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_i64(r, 0, (int64_t)ok);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_videoio_capture_read(void* mb_cap) {
  mbt_result* r = mbt_result_new();
  mbcv_mat* frame = NULL;
  int32_t ok = 0;
  if (mbcv_videoio_VideoCapture_read(mbcv_mbt_video_capture_unwrap(mb_cap), &frame, &ok,
                                     mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  if (ok && frame) mbt_result_put_mat(r, 0, frame);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_videoio_capture_release(void* mb_cap) {
  mbt_result* r = mbt_result_new();
  if (mbcv_videoio_VideoCapture_release(mbcv_mbt_video_capture_unwrap(mb_cap), mbt_result_err(r)) != 0) {
    mbt_result_mark_failed(r);
  }
  return mbt_result_wrap(r);
}
