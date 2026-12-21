#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/features.hpp>

#include <utility>
#include <vector>

struct mbcv_sift {
  cv::Ptr<cv::SIFT> ptr;
};

struct mbcv_keypoint_array {
  std::vector<cv::KeyPoint> items;
};

extern "C" {

void mbcv_sift_delete(mbcv_sift* sift) { delete sift; }

int32_t mbcv_features_SIFT_create(int32_t nfeatures, int32_t nOctaveLayers, double contrastThreshold,
                                  double edgeThreshold, double sigma, int32_t enable_precise_upscale,
                                  mbcv_sift** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_features_SIFT_create", "out must not be NULL");
    auto* h = new mbcv_sift();
    h->ptr = cv::SIFT::create(nfeatures, nOctaveLayers, contrastThreshold, edgeThreshold, sigma,
                              enable_precise_upscale != 0);
    if (!h->ptr) {
      delete h;
      mbcv_detail::bad_arg("mbcv_features_SIFT_create", "cv::SIFT::create returned null");
    }
    *out = h;
  });
}

int32_t mbcv_features_SIFT_detectAndCompute(mbcv_sift* self, const mbcv_mat* image, const mbcv_mat* mask,
                                            mbcv_keypoint_array** out_keypoints, mbcv_mat** out_descriptors,
                                            mbcv_error* err) {
  if (out_keypoints) *out_keypoints = nullptr;
  if (out_descriptors) *out_descriptors = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!self || !self->ptr) mbcv_detail::bad_arg("mbcv_features_SIFT_detectAndCompute", "null SIFT handle");
    if (!image) mbcv_detail::bad_arg("mbcv_features_SIFT_detectAndCompute", "image must not be NULL");
    if (!out_keypoints || !out_descriptors)
      mbcv_detail::bad_arg("mbcv_features_SIFT_detectAndCompute", "out params must not be NULL");
    std::vector<cv::KeyPoint> keypoints;
    cv::Mat descriptors;
    if (mask) {
      self->ptr->detectAndCompute(image->m, mask->m, keypoints, descriptors);
    } else {
      self->ptr->detectAndCompute(image->m, cv::noArray(), keypoints, descriptors);
    }
    auto* kp = new mbcv_keypoint_array();
    kp->items = std::move(keypoints);
    *out_keypoints = kp;
    *out_descriptors = new mbcv_mat{std::move(descriptors)};
  });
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
