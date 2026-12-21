#ifndef MBCV_INTERNAL_HPP
#define MBCV_INTERNAL_HPP

#include "mbcv.h"

#include <opencv2/core.hpp>
#include <opencv2/features.hpp>

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <string>
#include <utility>
#include <vector>

/* 句柄定义：仅 C++ shim 内部可见，不跨 C ABI。 */
struct mbcv_mat {
  cv::Mat m;
  /* 零拷贝视图：Mat 引用外部缓冲时，在释放/销毁时回调以释放 owner 引用。 */
  void (*owner_release)(void*) = nullptr;
  void* owner_ctx = nullptr;
};

struct mbcv_mat_array {
  std::vector<cv::Mat> items;
};

struct mbcv_int_array {
  std::vector<int> items;
};

struct mbcv_float_array {
  std::vector<float> items;
};

struct mbcv_keypoint_array {
  std::vector<cv::KeyPoint> items;
};

struct mbcv_point_array {
  std::vector<cv::Point> items;
};

struct mbcv_contours_array {
  std::vector<std::vector<cv::Point>> items;
};

namespace mbcv_detail {

inline char* dup_cstr(const char* s) {
  if (!s) return nullptr;
  const size_t n = std::strlen(s);
  char* p = static_cast<char*>(std::malloc(n + 1));
  if (!p) return nullptr;
  std::memcpy(p, s, n + 1);
  return p;
}

inline void set_err(mbcv_error* err, int32_t code, const char* message, const char* func) {
  if (!err) return;
  err->code = code;
  err->message = dup_cstr(message ? message : "unknown error");
  err->func = (func && func[0]) ? dup_cstr(func) : nullptr;
}

inline void bad_arg(const char* fn, const std::string& msg) {
  throw cv::Exception(cv::Error::StsBadArg, msg, fn ? std::string(fn) : std::string(), __FILE__, __LINE__);
}

/* 所有可能抛 C++ 异常的 shim 入口都经此保护：异常在此终止，绝不跨 C ABI。 */
template <class F>
inline int32_t guard(mbcv_error* err, F&& f) {
  try {
    f();
    return 0;
  } catch (const cv::Exception& e) {
    set_err(err, static_cast<int32_t>(e.code), e.what(), e.func.c_str());
    return 1;
  } catch (const std::exception& e) {
    set_err(err, -1, e.what(), nullptr);
    return 1;
  } catch (...) {
    set_err(err, -1, "unknown C++ exception", nullptr);
    return 1;
  }
}

inline mbcv_mat_array* make_mat_array(std::vector<cv::Mat>&& items) {
  auto* arr = new mbcv_mat_array;
  arr->items = std::move(items);
  return arr;
}

inline bool valid_mat_type(int32_t type) {
  if (type < 0) return false;
  const int depth = type & CV_MAT_DEPTH_MASK;
  const int cn = (type >> CV_CN_SHIFT) + 1;
  /* OpenCV 5 的 depth 取值 0..14（CV_8U..CV_8F_E4M3FNUZ），CV_DEPTH_MAX = 32 */
  if (depth < CV_8U || depth > 14) return false;
  if (cn < 1 || cn > CV_CN_MAX) return false;
  return type == CV_MAKETYPE(depth, cn);
}

}  // namespace mbcv_detail

#endif /* MBCV_INTERNAL_HPP */
