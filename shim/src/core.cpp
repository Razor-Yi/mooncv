#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/core.hpp>

#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <new>
#include <utility>

static void release_mat_owner(mbcv_mat* mat) {
  if (mat && mat->owner_release) {
    void (*cb)(void*) = mat->owner_release;
    void* ctx = mat->owner_ctx;
    mat->owner_release = nullptr;
    mat->owner_ctx = nullptr;
    cb(ctx);
  }
}

extern "C" {

uint32_t mbcv_abi_version(void) { return MBCV_ABI_VERSION; }

const char* mbcv_opencv_version(void) { return CV_VERSION; }

void mbcv_error_free(mbcv_error* err) {
  if (!err) return;
  std::free(err->message);
  std::free(err->func);
  err->message = nullptr;
  err->func = nullptr;
  err->code = 0;
}

void mbcv_mat_delete(mbcv_mat* mat) {
  if (mat) release_mat_owner(mat);
  delete mat;
}

mbcv_mat* mbcv_mat_empty(void) { return new mbcv_mat{}; }

size_t mbcv_mat_array_len(const mbcv_mat_array* arr) {
  return arr ? arr->items.size() : 0;
}

mbcv_mat* mbcv_mat_array_take(mbcv_mat_array* arr, size_t index) {
  if (!arr || index >= arr->items.size()) return nullptr;
  cv::Mat m = std::move(arr->items[index]);
  arr->items[index] = cv::Mat();
  return new mbcv_mat{std::move(m)};
}

void mbcv_mat_array_delete(mbcv_mat_array* arr) { delete arr; }

mbcv_mat_array* mbcv_mat_array_new(void) { return new mbcv_mat_array; }

void mbcv_mat_array_push(mbcv_mat_array* arr, const mbcv_mat* mat) {
  if (arr && mat) arr->items.push_back(mat->m);
}

mbcv_int_array* mbcv_int_array_new(void) { return new mbcv_int_array; }

void mbcv_int_array_push(mbcv_int_array* arr, int32_t value) {
  if (arr) arr->items.push_back(static_cast<int>(value));
}

void mbcv_int_array_delete(mbcv_int_array* arr) { delete arr; }

mbcv_float_array* mbcv_float_array_new(void) { return new mbcv_float_array; }

void mbcv_float_array_push(mbcv_float_array* arr, float value) {
  if (arr) arr->items.push_back(value);
}

void mbcv_float_array_delete(mbcv_float_array* arr) { delete arr; }

mbcv_point_array* mbcv_point_array_new(void) { return new mbcv_point_array; }

void mbcv_point_array_push(mbcv_point_array* arr, int32_t x, int32_t y) {
  if (arr) arr->items.emplace_back(static_cast<int>(x), static_cast<int>(y));
}

size_t mbcv_point_array_len(const mbcv_point_array* arr) {
  return arr ? arr->items.size() : 0;
}

void mbcv_point_array_get(const mbcv_point_array* arr, size_t index, int32_t* out_x, int32_t* out_y) {
  if (!arr || index >= arr->items.size()) return;
  const cv::Point& p = arr->items[index];
  if (out_x) *out_x = static_cast<int32_t>(p.x);
  if (out_y) *out_y = static_cast<int32_t>(p.y);
}

void mbcv_point_array_delete(mbcv_point_array* arr) { delete arr; }

mbcv_contours_array* mbcv_contours_array_new(void) { return new mbcv_contours_array; }

void mbcv_contours_array_begin(mbcv_contours_array* arr) {
  if (arr) arr->items.emplace_back();
}

void mbcv_contours_array_push_point(mbcv_contours_array* arr, int32_t x, int32_t y) {
  if (!arr) return;
  if (arr->items.empty()) arr->items.emplace_back();
  arr->items.back().emplace_back(static_cast<int>(x), static_cast<int>(y));
}

size_t mbcv_contours_array_len(const mbcv_contours_array* arr) {
  return arr ? arr->items.size() : 0;
}

size_t mbcv_contours_array_contour_len(const mbcv_contours_array* arr, size_t contour) {
  if (!arr || contour >= arr->items.size()) return 0;
  return arr->items[contour].size();
}

void mbcv_contours_array_get(const mbcv_contours_array* arr, size_t contour, size_t index,
                             int32_t* out_x, int32_t* out_y) {
  if (!arr || contour >= arr->items.size() || index >= arr->items[contour].size()) return;
  const cv::Point& p = arr->items[contour][index];
  if (out_x) *out_x = static_cast<int32_t>(p.x);
  if (out_y) *out_y = static_cast<int32_t>(p.y);
}

void mbcv_contours_array_delete(mbcv_contours_array* arr) { delete arr; }

int32_t mbcv_mat_rows(const mbcv_mat* mat) { return mat ? mat->m.rows : 0; }

int32_t mbcv_mat_cols(const mbcv_mat* mat) { return mat ? mat->m.cols : 0; }

int32_t mbcv_mat_channels(const mbcv_mat* mat) { return mat ? mat->m.channels() : 0; }

int32_t mbcv_mat_type(const mbcv_mat* mat) { return mat ? mat->m.type() : 0; }

size_t mbcv_mat_byte_len(const mbcv_mat* mat) {
  if (!mat || mat->m.empty()) return 0;
  return mat->m.total() * mat->m.elemSize();
}

void mbcv_mat_release(mbcv_mat* mat) {
  if (!mat) return;
  mat->m.release();
  release_mat_owner(mat);
}

int32_t mbcv_mat_new(int32_t rows, int32_t cols, int32_t type, mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_new", "out must not be NULL");
    if (rows <= 0 || cols <= 0) mbcv_detail::bad_arg("mbcv_mat_new", "rows and cols must be positive");
    if (!mbcv_detail::valid_mat_type(type)) mbcv_detail::bad_arg("mbcv_mat_new", "invalid Mat type code");
    cv::Mat m;
    m.create(rows, cols, type);
    *out = new mbcv_mat{std::move(m)};
  });
}

int32_t mbcv_mat_zeros(int32_t rows, int32_t cols, int32_t type, mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_zeros", "out must not be NULL");
    if (rows <= 0 || cols <= 0) mbcv_detail::bad_arg("mbcv_mat_zeros", "rows and cols must be positive");
    if (!mbcv_detail::valid_mat_type(type)) mbcv_detail::bad_arg("mbcv_mat_zeros", "invalid Mat type code");
    cv::Mat m = cv::Mat::zeros(rows, cols, type);
    *out = new mbcv_mat{std::move(m)};
  });
}

int32_t mbcv_mat_from_bytes(int32_t rows, int32_t cols, int32_t type,
                            const uint8_t* data, size_t len,
                            mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_from_bytes", "out must not be NULL");
    if (rows <= 0 || cols <= 0) mbcv_detail::bad_arg("mbcv_mat_from_bytes", "rows and cols must be positive");
    if (!mbcv_detail::valid_mat_type(type)) mbcv_detail::bad_arg("mbcv_mat_from_bytes", "invalid Mat type code");

    const size_t elem = static_cast<size_t>(CV_ELEM_SIZE(type));
    const uint64_t pixels = static_cast<uint64_t>(rows) * static_cast<uint64_t>(cols);
    const size_t max_size = (std::numeric_limits<size_t>::max)();
    if (pixels > static_cast<uint64_t>(max_size / elem)) {
      mbcv_detail::bad_arg("mbcv_mat_from_bytes", "image byte size overflows size_t");
    }
    const size_t expected = static_cast<size_t>(pixels) * elem;
    if (len != expected) {
      mbcv_detail::bad_arg("mbcv_mat_from_bytes", "buffer length does not match rows*cols*elemSize");
    }
    if (len > 0 && !data) {
      mbcv_detail::bad_arg("mbcv_mat_from_bytes", "data must not be NULL");
    }
    /* Mat 只拥有自己的数据：先 clone，绝不引用 MoonBit 缓冲。 */
    cv::Mat view(rows, cols, type, const_cast<uint8_t*>(data));
    cv::Mat owned = view.clone();
    *out = new mbcv_mat{std::move(owned)};
  });
}

int32_t mbcv_mat_from_bytes_borrowed(int32_t rows, int32_t cols, int32_t type,
                                     const uint8_t* data, size_t len,
                                     void (*owner_release)(void*), void* owner_ctx,
                                     mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "out must not be NULL");
    if (rows <= 0 || cols <= 0) mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "rows and cols must be positive");
    if (!mbcv_detail::valid_mat_type(type)) mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "invalid Mat type code");
    const size_t elem = static_cast<size_t>(CV_ELEM_SIZE(type));
    const uint64_t pixels = static_cast<uint64_t>(rows) * static_cast<uint64_t>(cols);
    const size_t max_size = (std::numeric_limits<size_t>::max)();
    if (pixels > static_cast<uint64_t>(max_size / elem)) {
      mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "image byte size overflows size_t");
    }
    const size_t expected = static_cast<size_t>(pixels) * elem;
    if (len != expected) {
      mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "buffer length does not match rows*cols*elemSize");
    }
    if (len > 0 && !data) mbcv_detail::bad_arg("mbcv_mat_from_bytes_borrowed", "data must not be NULL");
    cv::Mat view(rows, cols, type, const_cast<uint8_t*>(data));
    mbcv_mat* handle = new mbcv_mat{std::move(view)};
    handle->owner_release = owner_release;
    handle->owner_ctx = owner_ctx;
    *out = handle;
  });
}

int32_t mbcv_mat_copy_to(const mbcv_mat* mat, uint8_t* dst, size_t len, mbcv_error* err) {
  return mbcv_detail::guard(err, [&] {
    if (!mat) mbcv_detail::bad_arg("mbcv_mat_copy_to", "mat must not be NULL");
    const size_t expected = mbcv_mat_byte_len(mat);
    if (len != expected) {
      mbcv_detail::bad_arg("mbcv_mat_copy_to", "buffer length does not match Mat byte length");
    }
    if (len == 0) return;
    if (!dst) mbcv_detail::bad_arg("mbcv_mat_copy_to", "dst must not be NULL");
    if (mat->m.isContinuous()) {
      std::memcpy(dst, mat->m.data, len);
    } else {
      cv::Mat tmp = mat->m.clone();
      std::memcpy(dst, tmp.data, len);
    }
  });
}

int32_t mbcv_mat_clone(const mbcv_mat* mat, mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_clone", "out must not be NULL");
    if (!mat) mbcv_detail::bad_arg("mbcv_mat_clone", "mat must not be NULL");
    cv::Mat copy = mat->m.clone();
    *out = new mbcv_mat{std::move(copy)};
  });
}

int32_t mbcv_mat_roi(const mbcv_mat* mat, int32_t x, int32_t y, int32_t width, int32_t height,
                     mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_mat_roi", "out must not be NULL");
    if (!mat) mbcv_detail::bad_arg("mbcv_mat_roi", "mat must not be NULL");
    if (x < 0 || y < 0 || width <= 0 || height <= 0)
      mbcv_detail::bad_arg("mbcv_mat_roi", "roi rect must be positive and non-negative origin");
    if (x > mat->m.cols || y > mat->m.rows || width > mat->m.cols - x || height > mat->m.rows - y)
      mbcv_detail::bad_arg("mbcv_mat_roi", "roi rect is outside the Mat bounds");
    cv::Mat crop = mat->m(cv::Rect(x, y, width, height)).clone();
    *out = new mbcv_mat{std::move(crop)};
  });
}

}  // extern "C"
