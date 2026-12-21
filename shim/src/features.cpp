#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/features.hpp>

#include <utility>
#include <vector>

struct mbcv_keypoint_array {
  std::vector<cv::KeyPoint> items;
};

extern "C" {

mbcv_keypoint_array* mbcv_keypoint_array_new(void) { return new mbcv_keypoint_array(); }

void mbcv_keypoint_array_push(mbcv_keypoint_array* arr, double x, double y, double size,
                              double angle, double response, int32_t octave, int32_t class_id) {
  if (!arr) return;
  cv::KeyPoint kp;
  kp.pt = cv::Point2f(static_cast<float>(x), static_cast<float>(y));
  kp.size = static_cast<float>(size);
  kp.angle = static_cast<float>(angle);
  kp.response = static_cast<float>(response);
  kp.octave = static_cast<int>(octave);
  kp.class_id = static_cast<int>(class_id);
  arr->items.push_back(kp);
}

size_t mbcv_keypoint_array_len(const mbcv_keypoint_array* arr) { return arr ? arr->items.size() : 0; }

void mbcv_keypoint_array_get(const mbcv_keypoint_array* arr, size_t index, double* out_x, double* out_y,
                             double* out_size, double* out_angle, double* out_response,
                             int32_t* out_octave, int32_t* out_class_id) {
  if (!arr || index >= arr->items.size()) return;
  const cv::KeyPoint& kp = arr->items[index];
  if (out_x) *out_x = kp.pt.x;
  if (out_y) *out_y = kp.pt.y;
  if (out_size) *out_size = kp.size;
  if (out_angle) *out_angle = kp.angle;
  if (out_response) *out_response = kp.response;
  if (out_octave) *out_octave = kp.octave;
  if (out_class_id) *out_class_id = kp.class_id;
}

void mbcv_keypoint_array_delete(mbcv_keypoint_array* arr) { delete arr; }

}  // extern "C"
