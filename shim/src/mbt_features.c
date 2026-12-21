#include "mbcv_mbt_support.h"
#include "mbcv.h"

#include <stdlib.h>

void* mbcv_mbt_features_sift_create(int32_t nfeatures, int32_t nOctaveLayers, double contrastThreshold,
                                    double edgeThreshold, double sigma, int32_t enable_precise_upscale) {
  mbcv_sift* h = NULL;
  mbcv_error err = {0};
  if (mbcv_features_SIFT_create(nfeatures, nOctaveLayers, contrastThreshold, edgeThreshold, sigma,
                                enable_precise_upscale, &h, &err) != 0) {
    mbcv_error_free(&err);
    h = NULL;
  }
  return mbcv_mbt_sift_wrap(h);
}

static void* sift_detect_and_compute_impl(void* mb_sift, void* mb_image, void* mb_mask) {
  mbt_result* r = mbt_result_new();
  mbcv_keypoint_array* keypoints = NULL;
  mbcv_mat* descriptors = NULL;
  const int32_t rc = mbcv_features_SIFT_detectAndCompute(
      mbcv_mbt_sift_unwrap(mb_sift), mbcv_mbt_mat_unwrap(mb_image),
      mb_mask ? mbcv_mbt_mat_unwrap(mb_mask) : NULL, &keypoints, &descriptors, mbt_result_err(r));
  if (rc != 0) {
    mbt_result_mark_failed(r);
    return mbt_result_wrap(r);
  }
  mbt_result_put_keypoint_array(r, 0, keypoints);
  mbt_result_put_mat(r, 1, descriptors);
  return mbt_result_wrap(r);
}

void* mbcv_mbt_features_sift_detect_and_compute(void* mb_sift, void* mb_image, void* mb_mask) {
  return sift_detect_and_compute_impl(mb_sift, mb_image, mb_mask);
}

void* mbcv_mbt_features_sift_detect_and_compute_no_mask(void* mb_sift, void* mb_image) {
  return sift_detect_and_compute_impl(mb_sift, mb_image, NULL);
}
