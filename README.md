# moonbit-opencv — MoonBit native 封装 OpenCV 5.1

MoonBit 封装 OpenCV 5.1 的工程：**函数/类/常量名对齐 `cv2`，调用习惯遵循 MoonBit**，**仅支持 MoonBit native 目标**（wasm/js 不支持）。

- 仓库：`git@github.com:Razor-Yi/mooncv.git`（`master`）
- 本地路径：`E:\Study\cv2`
- 当前状态（2026-12-21，本机验证）：
  - `moon test --target native`：**53/53 通过**
  - `mbcv_smoke.exe`：**通过**（`mbcv smoke OK`）
  - 与 Python `opencv-python 5.1.0.95` 的自动像素对照 `tests/parity.py`：**5/5 通过**
  - `codegen/generate.py --check`：**generated files are up to date**（幂等）
  - 生成器产出：**158 个模块级函数**（6 个模块）+ **12 个类（10 个工厂 + 5 个构造 + 209 个方法）** + **1893 个常量**

---

## 功能覆盖

### 模块级函数（158 个，自动生成）

| 模块 | 数量 | 函数 |
|---|---|---|
| `imgproc` | 65 | `cvt_color`、`resize`、`gaussian_blur`、`blur`、`box_filter`、`sqr_box_filter`、`sep_filter2_d`、`median_blur`、`bilateral_filter`、`stack_blur`、`threshold`、`adaptive_threshold`、`canny`、`sobel`、`scharr`、`laplacian`、`dilate`、`erode`、`morphology_ex`、`get_structuring_element`、`get_gaussian_kernel`、`get_gabor_kernel`、`equalize_hist`、`warp_affine`、`warp_perspective`、`warp_polar`、`get_rect_sub_pix`、`filter2_d`、`remap`、`match_template`、`find_contours`、`find_contours_link_runs`、`connected_components`、`distance_transform`、`integral`、`pyr_down`、`pyr_up`、`calc_hist`、`calc_back_project`、`compare_hist`、`ellipse2_poly`、`get_text_size`、`get_font_scale_from_height`、`create_hanning_window`、`apply_color_map`、`blend_linear`、`alpha_composite`、`demosaicing`、`cvt_color_two_plane`、`corner_harris`、`corner_min_eigen_val`、`corner_eigen_vals_and_vecs`、`pre_corner_detect`、`hough_lines`、`hough_lines_p`、`hough_circles`、`hough_lines_point_set`、`pyr_mean_shift_filtering`、`undistort`、`circle`、`rectangle`、`line`、`put_text`、`draw_marker`、`ellipse` |
| `core` | 65 | `absdiff`、`add`、`add_weighted`、`bitwise_and`、`bitwise_not`、`bitwise_or`、`bitwise_xor`、`border_interpolate`、`compare`、`concat`、`convert_scale_abs`、`copy_make_border`、`copy_to`、`count_non_zero`、`dct`、`determinant`、`dft`、`div_spectrums`、`divide`、`exp`、`extract_channel`、`find_non_zero`、`flip`、`gemm`、`get_optimal_dft_size`、`hconcat`、`idct`、`idft`、`in_range`、`invert`、`log`、`lut`、`mahalanobis`、`magnitude`、`max`、`merge`、`min`、`min_max_loc`、`mul_spectrums`、`mul_transposed`、`multiply`、`norm`、`pca_back_project`、`pca_project`、`perspective_transform`、`phase`、`pow`、`psnr`、`reduce`、`reduce_arg_max`、`reduce_arg_min`、`repeat`、`reshape`、`rotate`、`scale_add`、`solve`、`solve_cubic`、`solve_poly`、`split`、`sqrt`、`subtract`、`sv_back_subst`、`transform`、`transpose`、`vconcat` |
| `geometry` | 19 | `bounding_rect`、`contour_area`、`arc_length`、`approx_poly_dp`、`approx_poly_n`、`convex_hull`、`convexity_defects`、`fit_line`、`get_affine_transform`、`get_rotation_matrix2_d`、`get_perspective_transform`、`invert_affine_transform`、`is_contour_convex`、`match_shapes`、`moments`、`min_enclosing_circle`、`min_enclosing_convex_polygon`、`min_enclosing_triangle`、`point_polygon_test` |
| `imgcodecs` | 7 | `imread`、`imwrite`、`imencode`、`imdecode`、`have_image_reader`、`have_image_writer`、`imwritemulti` |
| `features` | 1 | `good_features_to_track` |
| `highgui` | 1 | `current_ui_framework` |

覆盖范围概览：图像滤波/形态学/几何变换/直方图/轮廓/连通域/距离变换/积分图/角点/Hough/undistort；算术/逻辑/位运算/通道/布局变换/傅里叶与 DCT/矩阵与线性方程/统计；轮廓近似/凸包/拟合/仿射/点包含/最小包围/匹配；读写与能力查询；模块级角点检测；UI 框架查询。

完整 cv2 ↔ MoonBit 签名对照见自动生成的 [docs/api_mapping.md](docs/api_mapping.md)（`codegen/generate.py` 每次运行都会刷新）。

> 使用手册与完整示例代码：[docs/usage_manual.md](docs/usage_manual.md)（Mat 基础、图像处理流水线、错误处理、轮廓/几何/矩、直方图、几何变换、CLAHE/SIFT/ORB/VideoCapture，以及常见注意事项）。

### 类与工厂（全部由 codegen 自动生成）

自动生成（`codegen/emit_classes.py` + `allowlist.toml` 的 `[classes.X]`），共 12 个类、10 个工厂、5 个构造、209 个方法：

| 类 | 模块 | 存储/构造 | 工厂 | 方法数 | 主要能力 |
|---|---|---|---|---|---|
| `CLAHE` | `imgproc` | `Ptr` | `create_clahe` | 12 | `apply`、clip/tile/bitShift 参数、`clear`/`empty`/`collect_garbage`/`get_default_name`/`save` |
| `ORB` | `features` | `Ptr` | `orb_create` | 25 | `detect_and_compute`、`detect`、`compute`、描述子查询、参数 getter/setter |
| `SIFT` | `features` | `Ptr` | `sift_create` | 19 | `detect_and_compute`、`detect`、`compute`、描述子查询、参数 getter/setter |
| `VideoCapture` | `videoio` | 值构造 | `VideoCapture::new` / `new_from_file` / `new_from_index` | 8 | `open`、`read`、`grab`、`get`/`set`、`release`、`is_opened`、`get_backend_name` |
| `BackgroundSubtractorMOG2` | `video` | `Ptr` | `create_background_subtractor_mog2` | 18 | `apply`/`get_background_image`、history/mixtures/varThreshold/shadow 参数 |
| `BackgroundSubtractorKNN` | `video` | `Ptr` | `create_background_subtractor_knn` | 18 | `apply`/`get_background_image`、history/dist2/kNN/shadow 参数 |
| `DISOpticalFlow` | `video` | `Ptr` | `dis_optical_flow_create` | 18 | patch/scale/迭代/归一化/空间传播参数 getter/setter |
| `FarnebackOpticalFlow` | `video` | `Ptr` | `farneback_optical_flow_create` | 18 | numLevels/pyrScale/winSize/numIters/polyN/polySigma/flags 参数 |
| `GFTTDetector` | `features` | `Ptr` | `gftt_detector_create` | 22 | `detect`/`detect_and_compute`/`compute`、maxCorners/quality/minDistance/blockSize 等参数 |
| `MSER` | `features` | `Ptr` | `mser_create` | 19 | `detect`/`compute`、delta/area/variation/diversity/pass2Only 参数 |
| `VideoWriter` | `videoio` | 值构造 | `VideoWriter::new` / `new_from_file` | 7 | `open`、`write`、`get`/`set`、`release`、`is_opened`、`get_backend_name` |
| `StereoBM` | `stereo` | `Ptr` | `stereo_bm_create` | 25 | `compute`、blockSize/numDisparities/ROI/预滤波/纹理/唯一性/斑点参数 |

协议要点：

- `Ptr<Class>` 工厂类：`struct mbcv_<Class> { cv::Ptr<cv::Class> ptr; }`，工厂返回值通过信封槽 `MBT_KIND_OBJECT` 转成不透明类句柄，finalizer 释放 `cv::Ptr<T>`；类工厂全部自动发现（`[classes.X]` 可省略 `factory` 或写 `"auto"`，优先匹配 `X_create` / `createX`）
- 值构造类（`VideoCapture`、`VideoWriter`）：`struct mbcv_<Class> { cv::Class obj; }`，构造 shim 直接 `new mbcv_<Class>{ cv::Class(args...) }`，方法调用 `self->obj.method(...)`
- 方法首参隐式 `self`（raw shim/适配器首参，MoonBit 生成 `Type::method(self, ...)`）；`vector_KeyPoint` 输入/输出映射为 `Array[KeyPoint]`（`KeyPointList` / `expect_keypoints`）；`String` 返回值经 `MBT_KIND_STRING` 槽 + `expect_string` 返回；**InputOutputArray 的 `vector_KeyPoint` 参数（`compute` 的 `keypoints`）按输入+输出处理，MoonBit 标签为 `keypoints_in`**
- 基类方法（如 `Feature2D::detectAndCompute`、`Feature2D::detect`）在 `extract.py` 中按继承链合并进具体类

### 类型与容器支持

- **输入类型**：`Mat`、`Int`、`Double`、`Float`、`Bool`、`Size`、`Point`、`Point2f`、`Scalar`、`String`（UTF-8 传递）、`AlgorithmHint`
- **可选 Mat 的 None 语义**：头文件默认值为 `Mat()` / `Mat{}` / `noArray()` 的可选 Mat 参数生成 MoonBit 可选参数（如 `min_max_loc(src, mask? : Mat)`、`match_template(..., mask? : Mat)`）；省略该参数或传 None 时内部传入空 Mat 句柄，传 `mask=mat` 时走真实掩码
- **输出槽**：`Mat`、`Double`、`Float`、`Int`、`Bool`、`Point`（2 个 I64 槽）、`Size`（2 个 I64 槽）、`Point2f`（2 个 F64 槽）、`Rect`（4 个 I64 槽）、`Moments`（24 个 double 的 `F64_ARRAY` 槽）、`Bytes`、`String`（UTF-8 槽）、`MAT_ARRAY`、`KEYPOINT_ARRAY`（`vector<KeyPoint>` → `Array[KeyPoint]`）、`POINT_ARRAY`（`vector<Point>` → `Array[Point]`）、`CONTOURS_ARRAY`（`vector<vector<Point>>` → `Array[Array[Point]]`）、`OBJECT`（类句柄）
- **输入容器**：`Array[Mat]`（`merge` 等）、`Array[Int]`（`imwrite`/`imencode` 的 `params`、`calc_hist` 的 `channels`/`hist_size`）、`Array[Float]`（`calc_hist` 的 `ranges`）、`Array[KeyPoint]`（`Feature2D::compute`，`KeyPointList`）、`Array[Point]`（`PointList`）、`Array[Array[Point]]`（`ContoursList`）；模块级 emitter 与类 emitter 共用同一套输出/输入流程（含 `String`、`Array[KeyPoint]`、新容器与可选 Mat）
- **原地绘制与 ROI**：`circle`、`rectangle`、`line`、`put_text`、`draw_marker`、`ellipse` 的 `Mat` 输入/输出参数按共享 Mat 头处理（原地修改像素并返回 `Mat`）；`Mat::roi(x, y, width, height)` 返回 ROI 深拷贝，用于局部放大/二次精修
- **零拷贝视图**：`Mat::from_bytes_view(rows, cols, typ, data : Bytes)` 直接引用 MoonBit `Bytes` 内存，`moonbit_incref` 保持源缓冲存活，`release()`/finalizer 时 `moonbit_decref`（`Mat` 应作为只读输入）
- **错误模型**：统一 `raise CvError(code, message, func)`；`cv::Exception` 在 shim 边界内转成 `mbcv_error`，绝不跨 C ABI
- **提前释放**：`Mat::release()` 可提前释放；类句柄由外部对象 finalizer 回收

---

## 快速开始

### 本机环境（当前已就绪）

| 组件 | 位置 / 版本 |
|---|---|
| MoonBit | `C:\Users\Razor\.moon\bin\moon.exe`（`moon 0.1.20261207`），`moonbit.h` 位于 `C:\Users\Razor\.moon\include` |
| MSVC / CMake | Visual Studio 2022 Community（`D:\Program Files\Microsoft Visual Studio\2022\Community`）：MSVC 14.44、Windows SDK 10.0.26100、CMake 3.31.6（VS 自带） |
| OpenCV | 5.1.0，`C:\opencv`（`build\x64\vc16\lib\opencv_world510.lib`，DLL 在 `build\x64\vc16\bin`，源码在 `C:\opencv\sources`） |
| Python / uv | `uv 0.14.0`（`C:\Users\Razor\.local\bin\uv.exe`）；uv 管理的 CPython 3.15.3；`.venv` 内 `opencv-python 5.1.0.95` + `numpy 2.5.5` |

### 一键构建 + 测试

```powershell
cd E:\Study\cv2
.\scripts\build_native.cmd
# 或
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build_native.ps1
```

脚本依次执行：`uv run python codegen/generate.py`（重新生成绑定）→ CMake/MSVC 构建 `mbcv.lib`、`mbcv_mbt.lib`、`mbcv_smoke.exe` → 运行纯 C 冒烟 → 写入 `cv/moon.pkg` 的 native 链接参数 → `moon test --target native`。

常用参数：`-SkipCodegen`（复用已生成代码）、`-SkipMbt`（只构建纯 C shim）、`-SkipTests`、`-Config Debug`。

### 常用命令

```powershell
# 代码生成 / 幂等检查
uv run python codegen/generate.py --opencv C:\opencv\sources
uv run python codegen/generate.py --opencv C:\opencv\sources --check

# 与 Python cv2 逐像素对照（会自动跑 moon test 并比对 _parity_*.png）
uv run python tests/parity.py

# 手动跑 MoonBit 测试（需 OpenCV DLL 在 PATH）
$env:PATH = "C:\opencv\build\x64\vc16\bin;C:\Users\Razor\.moon\bin;$env:PATH"
moon test --target native
```

> `scripts/build_native.ps1` 保持 ASCII-only：Windows PowerShell 5.1 会把无 BOM 的 UTF-8 脚本按 ANSI(GBK) 读取，中文会解析失败。

### 示例项目：`examples/cylinder_finder`（找到圆柱端面白色圆边）

示例项目使用本封装处理大幅 TIFF（`E:\巴荒\sige\1_1_2026-12-14-19-39-58-8629.tif`，`42000 x 8192` 灰度，13 个工位），两阶段 `hough_circles` 定位每个圆柱端面**白色圆盘外圆边**（半径约 160–170 px）：

1. 1/8 缩放 + 高斯模糊 + `HoughCircles`（`min_radius=16, max_radius=23`）找候选；
2. x 方向聚类选出中心工位列（13 个圆）；
3. 原图 `Mat::roi` 局部块上全分辨率 `HoughCircles`（`min_radius=150, max_radius=178`）精修圆心/半径；
4. 输出 `result/cylinder_edges.csv`、整图标注 `cylinder_white_edges.png` 与 4x4 放大检查图 `cylinder_white_edges_contact.png`。

运行方式与结果说明见 [examples/cylinder_finder/README.md](examples/cylinder_finder/README.md)；当前本机已生成结果位于 `examples/cylinder_finder/result/`（共检出 13 个）。

---

## 目录结构

```text
E:\Study\cv2\
├─ moon.mod / pyproject.toml / uv.lock / .gitignore
├─ README.md
├─ docs/
│  ├─ api_mapping.md                     # 自动生成：cv2 ↔ MoonBit 函数/类/方法映射
│  └─ usage_manual.md                    # 使用手册与示例代码
├─ codegen/
│  ├─ extract.py                         # 复用 OpenCV hdr_parser/gen2 抽取函数/类/常量元数据
│  ├─ normalize.py                       # allowlist/重载选择/类型与返回形状归一化、类与工厂归一化
│  ├─ emit.py                            # 函数：C++ shim + C 适配器 + MoonBit sys/包装 + 常量 + API 文档
│  ├─ emit_classes.py                    # 类/工厂/构造：shim + 适配器 + MoonBit 类包装 + 文档类表
│  ├─ generate.py                        # 总入口；--check 幂等检查
│  ├─ allowlist.toml                     # 模块函数 + [classes.X] 允许清单
│  ├─ overrides.toml                     # 参数重命名、skip_shim 等手工规则
│  └─ out/                               # 中间产物（已 gitignore）
├─ shim/                                 # C++ 胶水层（纯 C ABI + MoonBit 适配器）
│  ├─ include/mbcv.h                     # 纯 C ABI 声明（手写 raw + 生成器函数/类）
│  ├─ include/mbcv_mbt_support.h         # 适配器/信封/外部对象支撑声明
│  ├─ src/core.cpp                       # 手写：mbcv_mat 生命周期、错误守卫、容器、零拷贝 owner 回调
│  ├─ src/imgcodecs.cpp                  # 手写：imread/imwrite/imencode 的路径安全 + 临时文件编码 raw shim
│  ├─ src/features.cpp                   # 手写：KeyPoint 数组容器辅助（mbcv_keypoint_array_*）
│  ├─ src/mbt_support.c                  # 手写：唯一 include moonbit.h 的支撑层
│  ├─ src/generated_*.cpp                # 生成器产出：函数/类 raw C ABI shim
│  ├─ src/generated_mbt_*.c              # 生成器产出：RawResult 适配器
│  └─ tests/smoke.c                      # 纯 C ABI 冒烟测试
├─ cv/                                   # MoonBit 包 `cv`（导入为 @cv）
│  ├─ types.mbt / ffi.mbt / sys.mbt      # 手写核心：类型、guard helpers、extern 声明
│  ├─ mat.mbt
│  ├─ *_test.mbt / *_wbtest.mbt          # 测试（53 个）
│  └─ ...
├─ examples/
│  └─ cylinder_finder/                   # 示例：TIFF 圆柱端面白色圆边定位（MoonBit 可执行项目）
│     ├─ moon.pkg / main.mbt / cylinder.mbt / stub.c / README.md
│     └─ result/                         # cylinder_edges.csv + 标注/拼接结果图
├─ tests/parity.py                       # 自动像素对照脚本
└─ scripts/build_native.ps1 / .cmd       # 一键构建/测试脚本
```

---

## 代码生成器流水线

1. **抽取（`extract.py`）**：从 OpenCV 源码 `modules/python/src2` 导入 `hdr_parser.py`/`gen2.py`，解析 `hdr_parser.opencv_hdr_list`（额外显式解析 `geometry/include/opencv2/geometry/2d.hpp`，它被 `geometry.hpp` include 但不在默认列表里），得到函数/类/重载/参数/默认值与 Python 可见名；常量值用 `.venv` 里 `cv2` 解析。输出 `codegen/out/raw_ir.json`。
2. **归一化（`normalize.py`）**：
   - 模块函数：读取 `allowlist.toml` 与 `overrides.toml`；丢弃 UMat 变体与不支持的类型/返回形状；丢弃 `dst` 类输出入参并按 Python 顺序放回返回值；可选参数转带标签可选参数；`Mat()`/`Mat{}`/`noArray()` 默认值映射为可选 Mat 的 None 语义（空 Mat）；遇到其他复合默认值（`Point(-1,-1)`、`Scalar()` 等）则停止暴露该参数及之后的参数（由 C++ 默认值补齐，记录在 `skipped_optional`）；
   - 类/工厂/构造：`normalize_classes()` 读取 `[classes.X]` 的 `factory`（可省略/`auto`，自动发现返回 `Ptr<X>` 的工厂函数）+ `methods` + `constructors`（`{ 名称 = gen2 构造变体序号 }`），支持 `Ptr<Class>` 工厂、隐式 `self` 绑定方法、`vector_KeyPoint` / `vector_Point` / `vector_vector_Point` 输入输出、`Size`/`Point2f` 输出与隐式 `self` 绑定方法；`extract.py` 按继承链合并基类方法（如 `Feature2D::detectAndCompute`）。
3. **发射**：
   - `emit.py`：`shim/src/generated_<module>.cpp`（raw C ABI）、`shim/src/generated_mbt_<module>.c`（适配器）、`cv/sys_generated.mbt`、`cv/<module>_generated.mbt`、`cv/constants_generated.mbt`、`docs/api_mapping.md`；
   - `emit_classes.py`：`shim/src/generated_classes_<module>.cpp`、`shim/src/generated_mbt_classes_<module>.c`、`cv/classes_<module>_generated.mbt`（Ptr 工厂类用 `ptr` 存储，构造类用 `obj` 值存储），并追加 `docs/api_mapping.md` 的类/工厂/构造表。
   - 两类适配器文件顶部都会显式发射对应 shim 的 C 原型（类适配器同时前向声明 `mbcv_<Class>`）：避免 `.c` 中隐式函数声明按默认参数提升把 `float` 提升为 `double`，确保 `Float` 参数（如 `approx_poly_n` 的 `epsilon_percentage`、ORB 的 `scale_factor`）按 32 位 float 正确传递。
4. **幂等检查**：`generate.py --check` 重新生成并比较所有生成文件，有差异则还原并退出 1。`CMakeLists.txt` 用 GLOB 自动纳入 `generated_*.cpp` / `generated_mbt_*.c`。

---

## 命名与惯用法适配

| 维度 | cv2 Python | MoonBit 封装 |
|---|---|---|
| 命名空间 | `cv2.foo` | `@cv.foo`（单包 `cv`） |
| 函数名 | `imread`、`cvtColor`、`matchTemplate`、`GaussianBlur` | 蛇形命名法（snake_case）：`cvt_color`、`match_template`、`gaussian_blur`、`canny`、`sobel`、`laplacian`、`min_max_loc`、`find_contours` 等 |
| 类/工厂/方法名 | `CLAHE`、`ORB_create`、`SIFT_create`、`createCLAHE`、`VideoCapture()`、`detectAndCompute` | 类名保持原名；工厂与方法蛇形：`orb_create`、`sift_create`、`create_clahe`、`detect_and_compute`、`get_default_name`、`VideoCapture::new()`/`new_from_file`/`new_from_index` |
| 常量 | `cv2.COLOR_BGR2GRAY` | 同名 `@cv.COLOR_BGR2GRAY`（`Int`） |
| 失败处理 | 返回 `None`/`False` 或 `cv2.error` | 统一 `raise CvError(code, message, func)`，用 `try!`/`catch`；`imwrite`/`imencode` 的 bool 成功标志转 `Unit`/`Bytes` + `raise` |
| 可选参数 | kwargs | 带标签可选参数 + 头文件默认值 |
| 几何/结构值 | tuple | `Size`/`Point`/`Point2f`/`Rect`/`Scalar`/`Moments`/`KeyPoint`（`pub(all) struct`） |
| 输出参数 | 可传 `dst` | 去掉 `dst` 入参，按 Python 返回顺序放到返回值/tuple |
| 多返回值 | tuple | tuple 解构；异质多输出如 `min_max_loc` 返回 `(Double, Double, Point, Point)` |
| 重载 | 运行时选择 | 生成期选定主签名（优先 Mat 变体、支持类型），拒绝原因写入报告 |
| 数组 | `numpy.ndarray` | `Mat`；`to_bytes()` / `from_bytes()` / `from_bytes_view()`（零拷贝只读视图） |
| 生命周期 | 引用计数 | 外部对象 + finalizer；`Mat::release()` 可提前释放；类句柄由 `cv::Ptr<T>` 持有 |
| 参数标签 | `type`、`C`、`L2gradient`、`method`、`clipLimit`、`maxCorners` | 蛇形化 + 关键字规避：`typ`、`c`、`l2gradient`、`method_`、`clip_limit`、`max_corners` 等 |

已使用的 FFI/环境约定（本机 `moon 0.1.20261207`）：

- `extern "C"` 的托管/指针参数必须标注 `#borrow(...)`（单独一行放在 `extern` 之前）
- 错误传播用 `try! expr` / `expr catch { ... }`；方法定义写 `pub fn Type::method(self : Type)`
- `moon.mod` / `moon.pkg` 文本格式；native 链接参数在 `cv/moon.pkg` 的 `options(link: {"native": {"cc-link-flags": "..."}})`，并需要 `pkgtype(kind: "library")`
- `moonbit.h`：`moonbit_string_t = uint16_t*`、`Moonbit_array_length`、`moonbit_make_string_raw`、`moonbit_make_bytes`、`moonbit_make_external_object`
- OpenCV 5 类型编码：`CV_CN_SHIFT = 5`，`CV_8UC3 = 64`（不是 16），depth 0..14
- CRT：MoonBit native 在 Windows 用 MSVC `cl` + 静态 CRT 链接，shim 用 `/MT`（`CMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded`）
- OpenCV world 包：`opencv_world510.lib`；运行期需要 `opencv_world510.dll` 在 `PATH`

---

## 测试清单（共 53 个）

- `cv/imgcodecs_test.mbt`：`Mat` 基础、`imread`/`imwrite` 往返、中文路径、20 次重复往返、错误路径、非法长度/类型
- `cv/imgcodecs_generated_test.mbt`：`imencode`/`imdecode` 往返、错误路径、`have_image_reader`/`have_image_writer`/`imwritemulti`
- `cv/imgproc_generated_test.mbt`：`cvt_color`/`threshold`/`resize`/`gaussian_blur`/`canny`/`dilate`/`blur`、错误路径、`ellipse2_poly`、`get_text_size`
- `cv/imgproc_ext_test.mbt`：`box_filter`/`sqr_box_filter`/`get_gaussian_kernel`/`get_gabor_kernel`/`get_rect_sub_pix`/`pyr_down`/`pyr_up`/`integral`/`stack_blur`/`get_font_scale_from_height`、`connected_components`/`distance_transform`/`find_contours_link_runs`、角点/颜色映射/`calc_hist`/`compare_hist`/`calc_back_project`、`circle`/`put_text` 原地绘制与 `Mat::roi`
- `cv/core_generated_test.mbt`：`convert_scale_abs`、`copy_make_border`、`min_max_loc` 可选 Mat 掩码（省略 / 显式 `mask=mask`）
- `cv/core_ops_test.mbt`：`add`/`subtract`/`absdiff`/`add_weighted`/`scale_add`/`min`/`max`/`multiply`/`divide`/位运算/`compare`/`in_range`/`count_non_zero`/`find_non_zero`、`flip`/`transpose`/`rotate`/`hconcat`/`vconcat`/`concat`/`repeat`/`reshape`/`extract_channel`、`norm`/`get_optimal_dft_size`/`determinant`/`magnitude`/`phase`/`psnr`/DFT/DCT/`solve`/`gemm`/`reduce`/`reduce_arg_max`
- `cv/container_generated_test.mbt`：`split`、`find_contours`
- `cv/input_generated_test.mbt`：`merge`、`imencode`/`imwrite` 的 `params`、`get_rotation_matrix2_d`
- `cv/geometry_generated_test.mbt`：`bounding_rect`、`contour_area`、`arc_length`、`min_max_loc`、`min_enclosing_circle`
- `cv/geometry_ext_test.mbt`：`convex_hull`/`is_contour_convex`/`approx_poly_dp`/`approx_poly_n`/`fit_line`/`min_enclosing_triangle`/`min_enclosing_convex_polygon`/`point_polygon_test`/`match_shapes`、`get_affine_transform`/`invert_affine_transform`/`transform`
- `cv/moments_perspective_test.mbt`：`moments`、`get_perspective_transform`
- `cv/calc_hist_test.mbt`：`calc_hist` 容器输入
- `cv/classes_generated_test.mbt`：自动生成的 `CLAHE`（含 `get_tiles_grid_size`/`get_default_name`）与 `ORB`（含 `descriptor_size`）工厂/方法
- `cv/classes_ext_test.mbt`：`BackgroundSubtractorMOG2`/`KNN`、`DISOpticalFlow`/`FarnebackOpticalFlow` 参数、`VideoWriter` 生命周期、`StereoBM` 参数
- `cv/features_test.mbt`：自动生成的 `SIFT`（工厂、`detect_and_compute`/`detect`/`compute`/`get_default_name`）、`GFTTDetector`（`detect` + 参数）、`MSER`（`detect` + 参数）
- `cv/videoio_test.mbt`：自动生成的 `VideoCapture` 构造（`new`/`new_from_file`）与方法（`open`/`is_opened`/`read`/`release`）
- `cv/highgui_generated_test.mbt`：模块级 `String` 输出 `current_ui_framework()`
- `cv/containers_wbtest.mbt`：白盒验证 `PointList`/`ContoursList` 构建释放句柄与 `empty_mat()`
- `cv/zerocopy_test.mbt`：`Mat::from_bytes_view` 源缓冲保活与释放
- `cv/parity_export_test.mbt`：导出 `_parity_*.png` 供 `tests/parity.py` 对照（脚本结束时清理）
---

## 已知注意点 / 后续

- **跨 CRT STL 归属已规避**：`mbcv.lib` 以 `/MT` 构建、OpenCV 官方 DLL 以 `/MD` 构建。`imwrite`/`imencode` 不再让 OpenCV 以 `/MD` 扩容 `std::vector<uchar>` 再由 shim `/MT` 析构，而是统一在 `shim/src/imgcodecs.cpp` 内经 ASCII 临时文件调用 `cv::imwrite`（编码与缓冲全部在 OpenCV DLL 内完成），再用 shim 自己的 CRT 文件流读回字节（`imencode` 输出用 `malloc` 复制给 C ABI；`imwrite` 用宽路径 `std::ofstream` 写入目标）。`imread` 用 `Mat` 头引用 shim 自己的文件缓冲后调用 `cv::imdecode`。非空 `params` 仍以只读 `const std::vector<int>&` 传入（OpenCV 不接管所有权）。
- **类/工厂全部由 codegen 生成**：12 个类中的 10 个 `Ptr` 工厂类与 `VideoCapture`/`VideoWriter` 两个值构造类均自动生成；不再有手写的类协议文件。仅 `shim/src/features.cpp` 保留 `KeyPoint` 数组容器辅助函数。
- **Float FFI 正确性**：生成器在 `.c` 适配器顶部发射精确 shim 原型，避免 C 隐式声明把 `float` 按默认参数提升为 `double`；`approx_poly_n` 的 `epsilon_percentage`、ORB 的 `scale_factor` 等 `Float` 参数已通过测试。
- **生成器通用能力已补齐**：模块与类两套 emitter 均支持 `Size`/`Point2f` 输出、`vector<Point>` 与 `vector<vector<Point>>` 输入输出容器、可选 Mat 的 `None` 语义、`String` 与 `vector<KeyPoint>` 输出及类工厂自动发现/命名。当前 `vector<vector<Point>>` 尚无 allowlist 中的 OpenCV 5 函数暴露，但 C ABI 容器、信封槽、MoonBit 构建句柄与两套 emitter 分支均已实现并通过 `mbcv_smoke`/白盒测试覆盖基础路径。
- **尚未支持 / 可继续扩展**：`UMat` 输入/输出（如 `DISOpticalFlow::calc`、`FarnebackOpticalFlow::calc`、`SparsePyrLKOpticalFlow::calc` 因输出为 `UMat` 暂未纳入 allowlist）、复杂容器（`vector_Rect`、`vector_DMatch`、`vector_Vec4f`、`vector<Point2f>` 输入、`std::map`）、枚举类型 setter（如 `ORB::setScoreType`）、`MSER::detectRegions`、GUI 窗口/交互函数（highgui 目前仅暴露 `current_ui_framework`）。更多类/模块可在 `allowlist.toml` 扩充并在 `overrides.toml` 调整。
- 仅支持 MoonBit native（Windows MSVC x64）；Wasm/JS 未支持。`.venv` 的 `uv python install 3.12` 曾因本机 aliyun 镜像 404 失败，当前使用 uv 托管 CPython 3.15.3（opencv-python 5.1.0.95 有 wheel）。

