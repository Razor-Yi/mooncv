#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/core.hpp>
#include <opencv2/imgcodecs.hpp>

#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <limits>
#include <string>
#include <utility>
#include <vector>

namespace {

std::string path_from_utf8(const uint8_t* path, size_t path_len) {
  return std::string(reinterpret_cast<const char*>(path), path_len);
}

std::filesystem::path make_temp_path(const std::string& ext) {
  static std::atomic<unsigned long long> counter{0};
  std::string suffix = ext;
  if (!suffix.empty() && suffix[0] != '.') suffix = "." + suffix;
  const auto tick = static_cast<unsigned long long>(
      std::chrono::steady_clock::now().time_since_epoch().count());
  const std::string name = "mbcv_tmp_" + std::to_string(tick) + "_" +
                           std::to_string(counter.fetch_add(1)) + suffix;
  std::error_code ec;
  const auto dir = std::filesystem::temp_directory_path(ec);
  return ec ? std::filesystem::path(name) : (dir / name);
}

struct TempFile {
  std::filesystem::path path;
  bool armed = true;
  ~TempFile() {
    if (armed) {
      std::error_code ec;
      std::filesystem::remove(path, ec);
    }
  }
  void disarm() { armed = false; }
};

/*
 * 编码不经过 std::vector<uchar> 跨 DLL 所有权：把图像写到 ASCII 临时文件（cv::imwrite
 * 在 OpenCV DLL 内完成全部编码/释放），再用 shim 自己的 CRT 文件流读回字节。
 * 这样避免 OpenCV 以 /MD 分配 std::vector 缓冲、shim 以 /MT 析构造成的跨 CRT 堆问题。
 * params 非空时仍以只读 const std::vector<int>& 传入（OpenCV 不接管其所有权）。
 */
std::vector<uchar> encode_image_bytes(const cv::Mat& img, const std::vector<int>& params,
                                      const std::string& ext, const char* fn) {
  TempFile tmp{make_temp_path(ext)};
  const std::string temp_name = tmp.path.string();
  const bool ok = params.empty() ? cv::imwrite(temp_name, img)
                                 : cv::imwrite(temp_name, img, params);
  if (!ok) mbcv_detail::bad_arg(fn, "cv::imwrite failed for temporary file");

  std::ifstream ifs(tmp.path, std::ios::binary);
  if (!ifs) mbcv_detail::bad_arg(fn, "cannot open temporary encoded file");
  std::vector<uchar> bytes((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
  if (bytes.empty()) mbcv_detail::bad_arg(fn, "encoded image is empty");
  return bytes;
}

}  // namespace

extern "C" {

/*
 * 文件读写走 std::filesystem::u8path + 宽字符路径（MSVC 支持）：
 * 读文件流 → imdecode；写文件时先编码到临时文件再拷贝字节到宽路径目标文件，
 * 避免不同 OpenCV 版本对非 ASCII 路径处理不一致，也避免跨 CRT 传递 STL 缓冲。
 */
int32_t mbcv_imgcodecs_imread(const uint8_t* path, size_t path_len, int32_t flags,
                              mbcv_mat** out, mbcv_error* err) {
  if (out) *out = nullptr;
  return mbcv_detail::guard(err, [&] {
    if (!out) mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "out must not be NULL");
    if (!path || path_len == 0) mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "filename must not be empty");

    const std::string name = path_from_utf8(path, path_len);
    const std::filesystem::path p = std::filesystem::u8path(name);

    std::ifstream ifs(p, std::ios::binary);
    if (!ifs) mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "cannot open file: " + name);
    std::vector<uchar> buf((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
    if (buf.empty()) mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "file is empty: " + name);
    if (buf.size() > static_cast<size_t>((std::numeric_limits<int>::max)())) {
      mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "file is too large to decode");
    }

    // 用 Mat 头引用本文件自己的缓冲（只读输入），不把 std::vector<uchar> 交给 OpenCV DLL 管理。
    cv::Mat raw(1, static_cast<int>(buf.size()), CV_8UC1, buf.data());
    cv::Mat img = cv::imdecode(raw, flags);
    if (img.empty()) mbcv_detail::bad_arg("mbcv_imgcodecs_imread", "failed to decode image: " + name);
    *out = new mbcv_mat{std::move(img)};
  });
}

int32_t mbcv_imgcodecs_imwrite(const uint8_t* path, size_t path_len,
                               const mbcv_mat* img, const mbcv_int_array* params,
                               mbcv_error* err) {
  return mbcv_detail::guard(err, [&] {
    if (!path || path_len == 0) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "filename must not be empty");
    if (!img) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "img must not be NULL");

    const std::string name = path_from_utf8(path, path_len);
    const std::filesystem::path p = std::filesystem::u8path(name);
    const std::string ext = p.extension().string();
    if (ext.empty()) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "filename has no extension: " + name);

    std::vector<int> params_vec;
    if (params) params_vec = params->items;
    const std::vector<uchar> bytes = encode_image_bytes(img->m, params_vec, ext, "mbcv_imgcodecs_imwrite");

    std::ofstream ofs(p, std::ios::binary);
    if (!ofs) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "cannot open file for writing: " + name);
    ofs.write(reinterpret_cast<const char*>(bytes.data()), static_cast<std::streamsize>(bytes.size()));
    if (!ofs) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "failed to write file: " + name);
  });
}

int32_t mbcv_imgcodecs_imencode(const uint8_t* ext, size_t ext_len, const mbcv_mat* img,
                                const mbcv_int_array* params,
                                uint8_t** out_buf_data, size_t* out_buf_len,
                                mbcv_error* err) {
  if (out_buf_data) *out_buf_data = nullptr;
  if (out_buf_len) *out_buf_len = 0;
  return mbcv_detail::guard(err, [&] {
    if (!ext || ext_len == 0) mbcv_detail::bad_arg("mbcv_imgcodecs_imencode", "ext must not be empty");
    if (!img) mbcv_detail::bad_arg("mbcv_imgcodecs_imencode", "img must not be NULL");
    if (!out_buf_data || !out_buf_len)
      mbcv_detail::bad_arg("mbcv_imgcodecs_imencode", "out params must not be NULL");

    const std::string ext_s(reinterpret_cast<const char*>(ext), ext_len);
    std::vector<int> params_vec;
    if (params) params_vec = params->items;
    const std::vector<uchar> bytes = encode_image_bytes(img->m, params_vec, ext_s, "mbcv_imgcodecs_imencode");

    const size_t n = bytes.size();
    uint8_t* buf = static_cast<uint8_t*>(std::malloc(n));
    if (!buf) mbcv_detail::bad_arg("mbcv_imgcodecs_imencode", "out of memory for encoded bytes");
    std::memcpy(buf, bytes.data(), n);
    *out_buf_data = buf;
    *out_buf_len = n;
  });
}

}  // extern "C"
