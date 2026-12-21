#include "mbcv.h"
#include "mbcv_internal.hpp"

#include <opencv2/core.hpp>
#include <opencv2/imgcodecs.hpp>

#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <utility>
#include <vector>

namespace {

std::string path_from_utf8(const uint8_t* path, size_t path_len) {
  return std::string(reinterpret_cast<const char*>(path), path_len);
}

}  // namespace

extern "C" {

/*
 * 文件读写走 std::filesystem::u8path + 宽字符路径（MSVC 支持），
 * 再调用 imdecode/imencode：避免不同 OpenCV 版本对非 ASCII 路径处理不一致。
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

    cv::Mat img = cv::imdecode(buf, flags);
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
    std::vector<uchar> buf;
    if (!cv::imencode(ext, img->m, buf, params_vec)) {
      mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "imencode failed for extension: " + ext);
    }
    if (buf.empty()) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "imencode produced empty output");

    std::ofstream ofs(p, std::ios::binary);
    if (!ofs) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "cannot open file for writing: " + name);
    ofs.write(reinterpret_cast<const char*>(buf.data()), static_cast<std::streamsize>(buf.size()));
    if (!ofs) mbcv_detail::bad_arg("mbcv_imgcodecs_imwrite", "failed to write file: " + name);
  });
}

}  // extern "C"
