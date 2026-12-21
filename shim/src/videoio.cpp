#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/videoio.hpp>

#include <string>
#include <utility>

struct mbcv_video_capture {
  cv::VideoCapture cap;
};

extern "C" {

void mbcv_video_capture_delete(mbcv_video_capture* cap) { delete cap; }

int32_t mbcv_videoio_VideoCapture_new(mbcv_video_capture** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_new", "out must not be NULL");
    *out = new mbcv_video_capture();
  });
}

int32_t mbcv_videoio_VideoCapture_open(mbcv_video_capture* self, const uint8_t* filename,
                                       size_t filename_len, int32_t* out_ok, mbcv_error* err) {
  if (out_ok) *out_ok = 0;
  return mbcv_detail::guard(err, [&] {
    if (!self) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_open", "self must not be NULL");
    if (!out_ok) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_open", "out_ok must not be NULL");
    const std::string name(reinterpret_cast<const char*>(filename), filename_len);
    *out_ok = self->cap.open(name) ? 1 : 0;
  });
}

int32_t mbcv_videoio_VideoCapture_isOpened(const mbcv_video_capture* self, int32_t* out_ok, mbcv_error* err) {
  if (out_ok) *out_ok = 0;
  return mbcv_detail::guard(err, [&] {
    if (!self) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_isOpened", "self must not be NULL");
    if (!out_ok) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_isOpened", "out_ok must not be NULL");
    *out_ok = self->cap.isOpened() ? 1 : 0;
  });
}

int32_t mbcv_videoio_VideoCapture_read(mbcv_video_capture* self, mbcv_mat** out_frame,
                                       int32_t* out_ok, mbcv_error* err) {
  if (out_frame) *out_frame = nullptr;
  if (out_ok) *out_ok = 0;
  return mbcv_detail::guard(err, [&] {
    if (!self) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_read", "self must not be NULL");
    if (!out_frame || !out_ok) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_read", "out params must not be NULL");
    cv::Mat frame;
    const bool ok = self->cap.read(frame);
    if (ok && !frame.empty()) {
      *out_frame = new mbcv_mat{std::move(frame)};
      *out_ok = 1;
    }
  });
}

int32_t mbcv_videoio_VideoCapture_release(mbcv_video_capture* self, mbcv_error* err) {
  return mbcv_detail::guard(err, [&] {
    if (!self) mbcv_detail::bad_arg("mbcv_videoio_VideoCapture_release", "self must not be NULL");
    self->cap.release();
  });
}

}  // extern "C"
