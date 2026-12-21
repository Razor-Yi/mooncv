# moonbit-opencv（M0 跑通 + M1 生成器 + M2 容器与 imgcodecs）

MoonBit 封装 OpenCV 5 的工程：**函数名对齐 `cv2`，调用习惯遵循 MoonBit**；**仅支持 MoonBit native 目标**（wasm/js 不支持）。

当前状态（2026-12-21，本机验证）：

- 纯 C ABI 冒烟测试 `mbcv_smoke.exe`：**通过**（`mbcv smoke OK`）
- `moon test --target native`：**32/32 通过**（`Mat` 基础、`imread`/`imwrite` 往返与中文路径、生成函数的像素/容器/复合值/参数/编解码/错误路径测试）
- 生成器：`codegen/` 已从 OpenCV 5.1 元数据生成 **39 个函数**（`imgproc` 23、`core` 5、`features` 1、`geometry` 6、`imgcodecs` 4）与 **1893 个常量**；映射表见 `docs/api_mapping.md`；`--check` 幂等检查通过
- 自动像素对照：`uv run python tests/parity.py`：**5/5 通过**（与 Python `opencv-python 5.1.0.95` 逐像素一致）

## 本机已搭建好的环境

| 组件 | 位置 / 版本 |
|---|---|
| MoonBit | `C:\Users\Razor\.moon\bin\moon.exe`（`moon 0.1.20261207`），`moonbit.h` 在 `C:\Users\Razor\.moon\include` |
| MSVC / CMake | Visual Studio 2022 Community（`D:\Program Files\Microsoft Visual Studio\2022\Community`）：MSVC 14.44、Windows SDK 10.0.26100、CMake 3.31.6（VS 内置） |
| OpenCV | 5.1.0，`C:\opencv`（官方 Windows world 预编译包：`build\x64\vc16\lib\opencv_world510.lib`，DLL 在 `build\x64\vc16\bin`；源码在 `C:\opencv\sources`，含 `modules\python\src2\hdr_parser.py` 供 M1 生成器用） |
| Python | uv 0.14.0（`C:\Users\Razor\.local\bin\uv.exe`）；uv 托管的 CPython 3.15.3；工程根目录 `.venv` 由 uv 创建，已装 `opencv-python 5.1.0.95` + `numpy 2.5.5`（与原生 OpenCV 5.1.0 版本对齐，供 M1 名称校验/像素对照） |

安装包/日志残留在 `C:\Users\Razor\Downloads\setup\`（可删）。

## 一键构建 + 测试

```powershell
# 在工程根目录 E:\Study\cv2
.\scripts\build_native.cmd
# 或（本机只有 Windows PowerShell 5.1，没有 pwsh）
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build_native.ps1
```

脚本会自动：定位 `C:\opencv\build`、`moonbit.h`、VS 内置 `cmake.exe` 和 `uv`；运行 `codegen/generate.py` 重新生成绑定；用 MSVC 构建 `mbcv.lib`、`mbcv_mbt.lib`、`mbcv_smoke.exe`；运行纯 C 冒烟；重写 `cv/moon.pkg` 的 native `cc-link-flags`；运行 `moon test --target native`。可选参数：`-SkipCodegen`（复用已生成代码）、`-SkipMbt`（只构建纯 C shim）、`-SkipTests`、`-Config Debug`。

> 说明：`build_native.ps1` 特意保持 ASCII-only，因为 Windows PowerShell 5.1 会把无 BOM 的 UTF-8 脚本按 ANSI(GBK) 读取，中文会导致解析报错。

手动运行测试时需要保证 `C:\opencv\build\x64\vc16\bin` 在 `PATH`（脚本已处理）：

```powershell
$env:PATH = "C:\opencv\build\x64\vc16\bin;C:\Users\Razor\.moon\bin;$env:PATH"
moon test --target native
```

## Python 工具环境（uv）

工程根目录的 `pyproject.toml` / `uv.lock` 由 uv 管理，虚拟环境在 `.venv`（Python 3.15.3）：

```powershell
uv sync                                                   # 按 uv.lock 恢复 .venv
uv run python -c "import cv2; print(cv2.__version__)"     # 5.1.0
uv run python codegen/generate.py --opencv C:\opencv\sources
```

说明：本机 uv 的 Python 下载镜像指向 aliyun，`uv python install 3.12` 会 404；当前直接使用已安装的 uv 托管 CPython 3.15.3（opencv-python 5.1.0.95 有对应 wheel）。若需其他 Python 版本，可先把 `UV_PYTHON_INSTALL_MIRROR` 设为官方源，或改 `%APPDATA%\uv\uv.toml` 里的镜像配置。

## 代码生成器（`codegen/`）

```powershell
uv run python codegen/generate.py --opencv C:\opencv\sources
uv run python codegen/generate.py --opencv C:\opencv\sources --check   # 幂等检查：有差异则退出 1 并还原
```

流水线：

- `codegen/extract.py`：导入 `C:\opencv\sources\modules\python\src2` 的 `hdr_parser.py`/`gen2.py` 解析 `opencv_hdr_list`（15 个头文件，跳过缺失的 `ml.hpp`），得到 327 个命名空间函数与 Python 可见名/重载/参数信息；常量值用 `.venv` 里 `opencv-python 5.1.0.95` 的 `cv2` 解析。产物 `codegen/out/raw_ir.json`。
- `codegen/normalize.py`：读 `allowlist.toml` 与 `overrides.toml`，筛选重载（丢弃 UMat 变体、不支持类型/输出形状的变体），把 `dst` 类输出参数从入参移到返回值，把可选参数转成带标签参数；遇到复合默认值（如 `Point(-1,-1)`、`Scalar()`、`Mat()`）就从该参数起停止暴露，剩余可选参数交给 C++ 默认值（记录在 `skipped_optional`）。产物 `codegen/out/normalized.json`、`unsupported.json`、`overload_report.json`。
- `codegen/emit.py`：生成三类产物：
  - `shim/src/generated_<module>.cpp`：raw C ABI shim（`mbcv_<module>_<name>`）
  - `shim/src/generated_mbt_<module>.c`：RawResult 适配器（`mbcv_mbt_<module>_<name>`）
  - `cv/sys_generated.mbt`、`cv/<module>_generated.mbt`、`cv/constants_generated.mbt`、`docs/api_mapping.md`
- 当前产物（39 个函数）：`imgproc`（23：`cvtColor`、`resize`、`gaussianBlur`、`blur`、`medianBlur`、`bilateralFilter`、`threshold`、`adaptiveThreshold`、`canny`、`sobel`、`laplacian`、`dilate`、`erode`、`morphologyEx`、`getStructuringElement`、`equalizeHist`、`warpAffine`、`warpPerspective`、`filter2D`、`remap`、`matchTemplate`、`findContours`、`calcHist`）；`core`（5：`convertScaleAbs`、`copyMakeBorder`、`split`、`merge`、`minMaxLoc`）；`features`（1：`goodFeaturesToTrack`）；`geometry`（6：`boundingRect`、`contourArea`、`arcLength`、`getRotationMatrix2D`、`getPerspectiveTransform`、`moments`）；`imgcodecs`（4：`imread`、`imwrite`、`imencode`、`imdecode`）。
- 说明：OpenCV 5.1 源码里 `geometry/2d.hpp` 被 `geometry.hpp` include 但不在 `hdr_parser.opencv_hdr_list` 中，`extract.py` 额外显式解析了它，因此 contour/geometry 函数可见。

### 类/工厂自动生成（`codegen/emit_classes.py`）

- `extract.py` 额外导出 gen2 的类元数据（`classes`：类的方法、重载、`Ptr<Class>` 工厂）；`normalize.normalize_classes()` 读取 `allowlist.toml` 的 `[classes.X]`（`factory` + `methods`），支持 `Ptr<Class>` 返回值与带隐式 `self` 的绑定方法。
- `emit_classes.py` 生成 `shim/src/generated_classes_<module>.cpp`、`shim/src/generated_mbt_classes_<module>.c`、`cv/classes_<module>_generated.mbt`：
  - 类句柄：`struct mbcv_<Class> { cv::Ptr<cv::Class> ptr; }`；工厂返回经信封新槽 `MBT_KIND_OBJECT`（`mbt_result_put_object` / `mbcv_mbt_result_take_object`）转成 MoonBit 不透明类型，finalizer 调删除函数释放 `cv::Ptr<T>`。
  - 方法：raw shim/适配器首参 `self`，MoonBit 生成 `Type::method(self, ...)` 包装；工厂名 `X_create` → `x_create`（如 `ORB_create` → `orb_create`）。
- 当前自动生成：`CLAHE`（工厂 `createCLAHE(clipLimit? = 40.0)` + `apply/setClipLimit/getClipLimit/setTilesGridSize/setBitShift/getBitShift`）与 `ORB`（工厂 `orb_create(nfeatures? = 500, scaleFactor? = 1.2, nlevels? = 8, edgeThreshold? = 31, firstLevel? = 0, wTA_K? = 2)` + 16 个 getter/setter），共 2 个工厂 + 22 个方法；测试 `cv/classes_generated_test.mbt`。
- 仍为手写协议示例：`VideoCapture`（构造重载/EOF `Option`）与 `SIFT`（`detectAndCompute` 的 `KeyPoint` 数组槽）。

### M2 能力（容器 / 复合值 / Bytes / imgcodecs）

- 复合值输出槽：`Point`（2 个 int 槽）与 `Rect`（4 个 int 槽）按顺序展开到信封的 `I64` 槽，MoonBit 侧由 `expect_point`/`expect_rect` 组装成值类型；支持输出参数指针类型 `double*`/`float*`/`int*`/`Point*`/`Rect*`（作为输出处理，如 `minMaxLoc` 的 6 个槽 → `expect_minmax` 返回 `(Double, Double, Point, Point)`）。已生成 `boundingRect`（→ `Rect`）、`contourArea`、`arcLength`（`Bool` 参数）与 `minMaxLoc`。
- 输出容器：`vector_Mat` → `Array[Mat]`（`split`、`findContours` 的 contours 输出）；C ABI 新增 `mbcv_mat_array`（`mbcv_mat_array_len/take/delete`）；信封槽 `MBT_KIND_MAT_ARRAY`；MoonBit helper `expect_mat_array`、`expect_mat_array_mat`。
- 输出字节流：`vector_uchar` → `Bytes`（`imencode`），复用信封 `BYTES` 槽和 `expect_bytes`。
- 输入容器与 `vector_int` 参数：`vector_Mat` 输入 → MoonBit `Array[Mat]`（`MatList` 经 `build_mat_list` 逐项构建，`merge` 已支持）；`vector_int` 参数 → `Array[Int]`（`IntList`，默认 `[]`），`imwrite`/`imencode` 的 `params` 已暴露。C ABI 新增 `mbcv_mat_array_new/push` 与 `mbcv_int_array_*`。
- `moments` 结构：新增 24 字段 `Moments` 值类型；C 侧用 `MBT_KIND_F64_ARRAY` 槽存放 24 个 double，`expect_moments` 读取后组装为 `Moments`（`moments(array, binaryImage? = false) -> Moments`）。
- `getPerspectiveTransform(src, dst, solveMethod? = DECOMP_LU) -> Mat` 已生成（OpenCV 5 的签名直接接受两个 Mat，不经过 `vector<Point2f>`）。
- `Point2f` 输入：拆成 2 个 `Double` 跨 FFI，新增 `Point2f` 值类型；已解锁 `getRotationMatrix2D(center, angle, scale) -> Mat`。
- 字符串输入：MoonBit `String` 在适配器经 `mbcv_mbt_string_to_utf8` 转 UTF-8 `(ptr, len)`，raw shim 构造 `std::string`；`#borrow` 覆盖 `String`/`Mat` 参数。
- bool 成败返回：`imwrite`/`imencode` 的 bool retval 作为成功标志（false 时 shim 产生 `CvError`），表现为 `imwrite -> Unit`、`imencode -> Bytes`。
- `imgcodecs` 已迁移进生成器：`cv/imgcodecs.mbt`、`shim/src/mbt_imgcodecs.c` 已删除；公开 `imread/imwrite/imencode/imdecode` 由 `cv/imgcodecs_generated.mbt` 提供，`imread` 默认 flags 对齐 cv2 5.1 的 `IMREAD_COLOR_BGR`。`imread`/`imwrite` 的 raw shim 仍保留手写 `shim/src/imgcodecs.cpp`（`u8path` + 文件流，保证中文路径可用），由 `overrides.toml` 的 `[skip_shim]` 跳过生成同名 raw 函数；`imencode`/`imdecode` 的 raw shim 由生成器产出。
- 新增测试：`cv/container_generated_test.mbt`（`split`、`findContours`）、`cv/core_generated_test.mbt`（`convertScaleAbs`、`copyMakeBorder`）、`cv/geometry_generated_test.mbt`（`boundingRect`、`contourArea`、`arcLength`、`minMaxLoc`）、`cv/imgcodecs_generated_test.mbt`（`imencode`/`imdecode` 往返及错误路径）、`cv/input_generated_test.mbt`（`merge`、`params` 数组、`getRotationMatrix2D`）、`cv/moments_perspective_test.mbt`（`moments`、`getPerspectiveTransform`）。
- 类/工厂协议示例 2（`cv::Ptr<T>`）：`SIFT::create(...)` / `sift_create(...)` 返回 `SIFT` 句柄（`cv::Ptr<cv::SIFT>`）；`SIFT::detectAndCompute(image, mask?) -> (Array[KeyPoint], Mat)`；新增 `KeyPoint` 值类型与 `MBT_KIND_KEYPOINT_ARRAY` 槽；测试 `cv/features_test.mbt`。
- 零拷贝缓冲视图：`Mat::from_bytes_view(rows, cols, typ, data)` 直接引用 MoonBit `Bytes` 内存并 `moonbit_incref` 持有源缓冲，`release()`/finalizer 时 `moonbit_decref`；`mbcv_mat` 增加 `owner_release/owner_ctx` 回调；测试 `cv/zerocopy_test.mbt`。
- 复杂容器输入：新增 `FloatList`（`vector<float>`），生成 `calcHist(images: Array[Mat], channels: Array[Int], mask: Mat, histSize: Array[Int], ranges: Array[Float], accumulate? : Bool = false) -> Mat`；测试 `cv/calc_hist_test.mbt`。
- 自动像素对照：`tests/parity.py` 运行 `moon test --target native` 后，用 `.venv` 里 Python `cv2` 重算同一输入，逐像素比对 MoonBit 导出的 `_parity_*.png`（`cv/parity_export_test.mbt`）；脚本结束时清理导出文件。

### M1 命名与习惯适配

- MoonBit 顶层函数名必须小写开头：`cv2.Canny/GaussianBlur/Sobel/Laplacian` 对应 `@cv.canny/@cv.gaussianBlur/@cv.sobel/@cv.laplacian`，其余名字与 cv2 完全一致。
- 参数标签按 MoonBit 规则调整：`type`→`typ`、`C`→`c`、`L2gradient`→`l2gradient`、`method`→`method_`（`overrides.toml` + 关键字规则）。
- 省略的可选参数（如 `blur` 的 `anchor/borderType`、`dilate` 的 `anchor/iterations/borderType/borderValue`）沿用 OpenCV C++ 默认值，`docs/api_mapping.md` 每个函数都有列出。
- 手写 `cv/constants.mbt` 已删除，常量全部由 `cv/constants_generated.mbt` 生成（1893 个，包含 `CV_8UC*` 等宏常量）。

## 目录

- `shim/`：C++ OpenCV 胶水层。纯 C ABI（`include/mbcv.h`）+ MoonBit 适配器（`include/mbcv_mbt.h`）；`src/core.cpp`、`src/imgcodecs.cpp`（手写：Mat 生命周期、UTF-8 路径安全的 `imread`/`imwrite` raw shim）与 `src/generated_*.cpp`、`src/generated_mbt_*.c`（生成器产出）。可独立用纯 C 程序（`tests/smoke.c`）测试。
- `cv/`：MoonBit 包 `cv`（`@cv.imread`、`@cv.imwrite`、`Mat`、`CvError`、生成函数与常量等）。
- `codegen/`：M1 代码生成器（`extract.py`、`normalize.py`、`emit.py`、`generate.py`、`allowlist.toml`、`overrides.toml`）。
- `docs/api_mapping.md`：自动生成的 cv2 ↔ MoonBit API 映射表。
- `tests/parity.py`：MoonBit ↔ Python `cv2` 自动像素对照脚本。
- `scripts/build_native.ps1` / `build_native.cmd`：一键构建/测试（Windows MSVC + Windows PowerShell 5.1）。
- `cv/moon.pkg`：含 `pkgtype(kind: "library")` 与 native 链接参数（库路径由脚本生成，当前指向 `build/shim/Release` 与 `C:/opencv`）。

## 已解决的环境/移植适配点（重要经验）

1. **OpenCV 5 类型编码变了**：`CV_CN_SHIFT = 5`（OpenCV 4 是 3），所以 `CV_8UC3 = 64`（不是 16）；`depth` 扩展到 0..14（`CV_16F=7`、`CV_16BF=8`、`CV_Bool=9`、`CV_64U/64S/32U`、FP8）。`constants.mbt` 与 `valid_mat_type` 已按 OpenCV 5 更新。
2. **CRT 必须一致**：MoonBit native 在 Windows 上用 MSVC `cl` 链接，默认静态 CRT（`libcmt/libucrt`）。因此 `shim/CMakeLists.txt` 设置了 `CMAKE_MSVC_RUNTIME_LIBRARY = MultiThreaded`（`/MT`）；否则会报 `__imp_fgetc` 等未解析符号。
3. **`moonbit.h` 实际 API**（已修正 `mbt_support.c`）：
   - `moonbit_string_t = uint16_t*`；长度用 `Moonbit_array_length(s)`；构造用 `moonbit_make_string_raw(len)` 后写入 UTF-16。
   - `moonbit_make_bytes(size, init)`；`moonbit_bytes_t = uint8_t*`。
   - `moonbit_make_external_object(finalize, payload_size)` 返回 payload 起始指针，finalizer 收到同一 payload 指针。
4. **新版 MoonBit 语法（0.1.20261207）**：
   - 工程清单是 `moon.mod` / `moon.pkg` 文本格式（非 JSON）；native 链接参数写在 `cv/moon.pkg` 的 `options(link: {"native": {"cc-link-flags": "..."}})`。
   - `extern "C"` 的托管参数必须标注 `#borrow(...)`（单独一行放在 `extern` 之前），否则报 `unannotated_ffi`。
   - 错误传播用 `try! expr` / `expr catch { ... }`；`try { ... } catch { ... }` 块内遇到错误自动跳转。
   - 方法定义要写 `pub fn Mat::rows(self : Mat)`；`pub type MatType Int` 不是带构造器 newtype，改用 `pub type MatType = Int` 别名 + `Int` 常量。
   - `_test.mbt` 黑盒测试里用 `@cv.` 限定名。
5. **OpenCV world 包**：`find_package(OpenCV 5 REQUIRED COMPONENTS core imgcodecs)` 能正常解析为 `opencv_world510`；运行期需要 `opencv_world510.dll` 在 `PATH`。

## M0 已覆盖

- `Mat`：`new` / `zeros` / `from_bytes` / `to_bytes` / `clone` / `release` / `rows` / `cols` / `channels` / `typ` / `is_empty` / `byte_len`
- 图形编解码：`imread` / `imwrite`（M0 暂不带 `params`）
- 错误：`CvError(code, message, func)`，失败路径 `raise`
- 测试：`shim/tests/smoke.c` + `cv/imgcodecs_test.mbt`

## 设计要点

- 四层边界：`cv/*.mbt`（MoonBit 类型/包装）→ `ffi.mbt`（guard helpers）→ `mbt_*.c` 适配器（调用信封 RawResult）→ `shim` 纯 C ABI → OpenCV。
- 调用信封：适配器返回 `RawResult` 外部对象，承载状态、错误和最多 8 个输出槽；`expect_*` helpers 统一取结果、释放信封、失败 `raise`。
- 字符串：C ABI 用 UTF-8 + 显式长度；MoonBit `String`（UTF-16）与 UTF-8 的转换只在 `mbt_support.c`。
- 文件读写：`imread`/`imwrite` 走 `std::filesystem::u8path` + 文件流 + `imdecode`/`imencode`，中文路径已验证通过。

## 已知注意点 / 后续

- `mbcv.lib` 以 `/MT` 构建，而 OpenCV DLL 官方包是 `/MD`；`imwrite` 的 `std::vector<uchar>` 在 `cv::imencode` 内扩容、在 shim 内析构，属于跨 CRT 传递 STL 容器。当前 20 次往返测试正常；后续可改为直接 `cv::imwrite`/`cv::imread`（需验证 OpenCV 5 的 UTF-8 路径支持）或避免 STL 跨边界。
- 仍可继续：把 `SIFT` / `VideoCapture` 也迁入类 codegen（需要 KeyPoint 输出槽与构造重载规则接入生成器）；继续扩充 allowlist 与类方法（如 ORB 继承自 Feature2D 的 detect/compute）；更多像素对照用例。
- 下一步：把 SIFT/VideoCapture 迁入类 codegen，支持 KeyPoint 输出类型、构造重载与静态工厂统一命名规则；扩充更多类与函数。
- 生成器待补：类/方法/构造命名规则（gen2 的静态工厂展开，如 `SIFT_create`）；`--check` 已可用，`docs/api_mapping.md` 自动生成，`CMakeLists.txt` 已用 GLOB 自动纳入生成源。
