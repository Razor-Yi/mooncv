# mooncv 使用手册（MoonBit native 封装 OpenCV 5.1）

本手册示例均基于当前仓库生成的 `@cv.*` API，仅适用于 MoonBit native 目标（Windows MSVC x64）。完整 cv2 ↔ MoonBit 签名对照见 [api_mapping.md](api_mapping.md)。

## 1. 接入与运行

本仓库的 `cv/` 目录是 MoonBit 包 `cv`。最省事的验证方式：把示例放进 `cv/` 下的 `*_test.mbt`（或 `*_wbtest.mbt`），先执行一次完整构建：

```powershell
cd E:\Study\cv2
.\scripts\build_native.cmd          # 生成绑定 + 构建 mbcv/mbcv_mbt + 冒烟 + moon test
```

之后手动运行测试：

```powershell
$env:PATH = "C:\opencv\build\x64\vc16\bin;C:\Users\Razor\.moon\bin;$env:PATH"
moon test --target native
```

在自己的可执行包中使用时，在 `moon.pkg` 中 `import { "razor/opencv/cv" }`，并按 `cv/moon.pkg` 配置相同的 native 链接参数（`cc-link-flags` 指向 `mbcv_mbt.lib`、`mbcv.lib`、`opencv_world510.lib`）。

## 2. Mat 基础与文件读写

```moonbit
test "mat basics" {
  // 2x2 三通道 BGR 图像，字节依次为 1..12
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  println("image: \{img.rows()} x \{img.cols()}, channels=\{img.channels()}")

  // 拷贝成 MoonBit Bytes
  let bytes = try! img.to_bytes()
  assert_eq(bytes, data)

  // 深拷贝与提前释放
  let copy = try! img.clone()
  img.release()
  assert_true(img.is_empty())
  assert_eq(try! copy.to_bytes(), data)

  // 零拷贝只读视图：Mat 直接引用 Bytes，并持有其引用直到 release/回收
  let view = try! @cv.Mat::from_bytes_view(2, 2, @cv.CV_8UC3, data)
  let gray = try! @cv.cvt_color(view, @cv.COLOR_BGR2GRAY)
  assert_eq(gray.channels(), 1)
}
```

`Mat` 常用方法：

```moonbit
pub fn Mat::new(rows : Int, cols : Int, typ : MatType) -> Mat raise CvError
pub fn Mat::zeros(rows : Int, cols : Int, typ : MatType) -> Mat raise CvError
pub fn Mat::from_bytes(rows : Int, cols : Int, typ : MatType, data : Bytes) -> Mat raise CvError
pub fn Mat::from_bytes_view(rows : Int, cols : Int, typ : MatType, data : Bytes) -> Mat raise CvError
pub fn to_bytes(self : Mat) -> Bytes raise CvError
pub fn clone(self : Mat) -> Mat raise CvError
pub fn release(self : Mat) -> Unit
pub fn rows(self : Mat) -> Int
pub fn cols(self : Mat) -> Int
pub fn channels(self : Mat) -> Int
pub fn typ(self : Mat) -> MatType
pub fn is_empty(self : Mat) -> Bool
pub fn byte_len(self : Mat) -> Int64
```

## 3. 错误处理

失败统一 `raise CvError(code, message, func)`（对应 OpenCV `cv::Exception`）。`try!` 在失败时中止当前流程；需要自行处理时用 `try/catch`：

```moonbit
fn load_or_report(path : String) -> Unit {
  let img = try {
    @cv.imread(path)
  } catch {
    @cv.CvError(code, message, _) => {
      println("OpenCV error \{code}: \{message}")
      return
    }
  }
  println("loaded \{img.rows()} x \{img.cols()}")
}
```

- `imread` 失败不会返回 `None`，而是 `CvError`。
- `imwrite` 返回 `Unit`、`imencode` 返回 `Bytes`，成功即正常返回，失败 `raise`。
- `VideoCapture::read()` 是显式 `(Bool, Mat)`：流结束/未打开返回 `(false, 空 Mat)`，不算错误。

## 4. 读图、处理、写图流水线

```moonbit
test "pipeline" {
  let img = try! @cv.imread("input.png")           // 默认 IMREAD_COLOR_BGR
  let gray = try! @cv.cvt_color(img, @cv.COLOR_BGR2GRAY)

  let ksize : @cv.Size = { width: 5, height: 5 }
  let blurred = try! @cv.gaussian_blur(gray, ksize, 1.0)

  let (ret, binary) = try! @cv.threshold(blurred, 127.0, 255.0, @cv.THRESH_BINARY)
  println("threshold retval: \{ret}")

  let edges = try! @cv.canny(binary, 50.0, 150.0)

  // 形态学：矩形结构元 + 膨胀
  let kernel = try! @cv.get_structuring_element(@cv.MORPH_RECT, ksize)
  let dilated = try! @cv.dilate(edges, kernel)

  // 写 PNG，并带压缩参数
  let params : Array[Int] = [@cv.IMWRITE_PNG_COMPRESSION, 3]
  try! @cv.imwrite("output.png", dilated, params=params)

  // 内存编码为 Bytes；再解码回 Mat
  let png = try! @cv.imencode(".png", dilated)
  let raw = try! @cv.Mat::from_bytes(1, png.length(), @cv.CV_8UC1, png)
  let decoded = try! @cv.imdecode(raw, @cv.IMREAD_COLOR_BGR)
  assert_eq(decoded.is_empty(), false)
}
```

其他常用图像算子：

```moonbit
let resized = try! @cv.resize(img, dsize, fx=0.0, fy=0.0, interpolation=@cv.INTER_LINEAR)
let scaled = try! @cv.convert_scale_abs(img, alpha=1.5, beta=10.0)
let padded = try! @cv.copy_make_border(img, 10, 10, 10, 10, @cv.BORDER_CONSTANT)
let equalized = try! @cv.equalize_hist(gray)
let filtered = try! @cv.filter2_d(img, -1, kernel)
let blurred2 = try! @cv.blur(img, ksize)
let median = try! @cv.median_blur(img, 5)
let bilateral = try! @cv.bilateral_filter(img, 5, 50.0, 50.0)
let sobel = try! @cv.sobel(img, @cv.CV_16S, 1, 0)
let laplacian = try! @cv.laplacian(img, @cv.CV_16S)
let morphed = try! @cv.morphology_ex(img, @cv.MORPH_OPEN, kernel)
```

## 5. 轮廓、几何与矩

```moonbit
test "contours and geometry" {
  // 4x4 二值图，中间 2x2 为白色方块
  let bin_data : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let img = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin_data)

  // 返回 (Array[Mat], hierarchy Mat)
  let (contours, hierarchy) = try! @cv.find_contours(
    img,
    @cv.RETR_EXTERNAL,
    @cv.CHAIN_APPROX_SIMPLE,
  )
  assert_eq(contours.length(), 1)

  let contour = contours[0]
  let box = try! @cv.bounding_rect(contour)     // Rect { x, y, width, height }
  println("bbox: (\{box.x}, \{box.y}) \{box.width} x \{box.height}")
  let area = try! @cv.contour_area(contour)
  let perimeter = try! @cv.arc_length(contour, true)
  println("area=\{area}, perimeter=\{perimeter}")

  // 24 字段 Moments 值类型
  let m = try! @cv.moments(img, binary_image=true)
  println("m00=\{m.m00}, m10=\{m.m10}, m01=\{m.m01}")

  // 多输出用 tuple 解构；可选 Mat 参数可直接省略（None -> 空 Mat）或按标签传 Mat
  let (min_val, max_val, min_loc, max_loc) = try! @cv.min_max_loc(img)
  println("min=\{min_val}@(\{min_loc.x},\{min_loc.y}) max=\{max_val}@(\{max_loc.x},\{max_loc.y})")
  let some_mask = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, b"\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff")
  let _ = try! @cv.min_max_loc(img, mask=some_mask)

  // ellipse2_poly 返回 Array[Point]；min_enclosing_circle 返回 (Point2f, Double)
  let pts = try! @cv.ellipse2_poly({ x: 10, y: 10 }, { width: 10, height: 5 }, 0, 0, 360, 90)
  assert_true(pts.length() >= 4)
  let (text_size, baseline) = try! @cv.get_text_size("Hello", @cv.FONT_HERSHEY_SIMPLEX, 1.0, 1)
  println("text=\{text_size.width}x\{text_size.height} baseline=\{baseline}")
}
```

`Moments` 包含标准 24 个字段：`m00..m03`、`mu20..mu03`、`nu20..nu03`。

## 6. 通道拆分/合并与直方图

```moonbit
test "channels and histogram" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let bgr = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)

  let planes = try! @cv.split(bgr)             // Array[Mat]，3 个单通道
  assert_eq(planes.length(), 3)
  let merged = try! @cv.merge(planes)          // 重新合并
  assert_eq(try! merged.to_bytes(), data)

  // calc_hist：容器参数均直接传 MoonBit 数组
  let gray = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x03\x04")
  let mask = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\xff\xff\xff\xff")
  let images : Array[Mat] = [gray]
  let channels : Array[Int] = [0]
  let hist_size : Array[Int] = [256]
  let ranges : Array[Float] = [0.0, 256.0]
  let hist = try! @cv.calc_hist(images, channels, mask, hist_size, ranges)
  assert_eq(hist.rows(), 1)
  assert_eq(hist.cols(), 256)
  assert_eq(hist.typ(), @cv.CV_32FC1)
}
```

## 7. 旋转、仿射与透视变换

```moonbit
test "geometric transforms" {
  let img = try! @cv.imread("input.png")
  let dsize : @cv.Size = { width: img.cols(), height: img.rows() }

  // 旋转与缩放矩阵（Point2f + 角度 + 缩放）
  let center : @cv.Point2f = { x: 100.0, y: 80.0 }
  let rot = try! @cv.get_rotation_matrix2_d(center, 15.0, 1.0)
  let rotated = try! @cv.warp_affine(img, rot, dsize)

  // 四点透视变换：先构造 4x1 CV_32FC2 的 Mat，再做 get_perspective_transform
  // （src_pts/dst_pts 用 Mat::from_bytes 传入 4 个点的 float32 字节）
  // let h = try! @cv.get_perspective_transform(src_pts, dst_pts)
  // let warped = try! @cv.warp_perspective(img, h, dsize)
  assert_eq(rotated.rows(), img.rows())
  assert_eq(rotated.cols(), img.cols())
}
```

## 8. 自动生成的类与工厂

### CLAHE（对比度受限自适应直方图均衡）

```moonbit
test "CLAHE" {
  let gray = try! @cv.imread("input.png", flags=@cv.IMREAD_GRAYSCALE)
  let clahe = try! @cv.create_clahe(clip_limit=2.0)
  let out = try! clahe.apply(gray)
  try! clahe.set_clip_limit(3.5)
  assert_eq(try! clahe.get_clip_limit(), 3.5)
  let grid : @cv.Size = { width: 8, height: 8 }
  try! clahe.set_tiles_grid_size(grid)
  let actual_grid = try! clahe.get_tiles_grid_size()
  assert_eq(actual_grid.width, 8)
  assert_eq(actual_grid.height, 8)
  assert_eq(out.channels(), 1)
}
```

### SIFT / ORB（特征点与描述子）

`detect_and_compute(image, mask, use_provided_keypoints?)` 的 `mask` 为与图像同尺寸的 8 位 Mat（非零处参与检测；示例中传入 `gray` 自身作为非零掩码，实际应用中建议传自定义 ROI 掩码或全 255 Mat）。`compute(image, keypoints_in)` 接受已有 `Array[KeyPoint]` 并返回更新后的关键点与描述子。

```moonbit
test "SIFT / ORB features" {
  let gray = try! @cv.imread("input.png", flags=@cv.IMREAD_GRAYSCALE)

  let sift = try! @cv.sift_create()
  let (kps, desc) = try! sift.detect_and_compute(gray, gray)
  println("SIFT keypoints=\{kps.length()} desc=\{desc.rows()}x\{desc.cols()}")
  // desc 为 N x 128 CV_32FC1

  // 用已有 keypoints 重新计算描述子
  let (kps2, desc2) = try! sift.compute(gray, kps)
  assert_eq(desc2.rows(), kps2.length())
  let sift_name = try! sift.get_default_name()

  // ORB：nfeatures 等可选参数带默认值
  let orb = try! @cv.orb_create(nfeatures=300)
  let (okps, odesc) = try! orb.detect_and_compute(gray, gray)
  assert_eq(odesc.rows(), okps.length())
  let orb_name = try! orb.get_default_name()
  println("\{sift_name}/\{orb_name}: \{okps.length()} ORB keypoints")
}
```

常用类方法：

```moonbit
// SIFT
pub fn sift_create(nfeatures? : Int = 0, n_octave_layers? : Int = 3,
                   contrast_threshold? : Double = 0.04, edge_threshold? : Double = 10.0,
                   sigma? : Double = 1.6, enable_precise_upscale? : Bool = false) -> SIFT raise CvError
pub fn SIFT::detect_and_compute(self : SIFT, image : Mat, mask : Mat, use_provided_keypoints? : Bool = false) -> (Array[KeyPoint], Mat) raise CvError
pub fn SIFT::compute(self : SIFT, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat) raise CvError
pub fn SIFT::get_default_name(self : SIFT) -> String raise CvError

// ORB
pub fn orb_create(nfeatures? : Int = 500, scale_factor? : Float = 1.2, nlevels? : Int = 8,
                  edge_threshold? : Int = 31, first_level? : Int = 0, wta_k? : Int = 2) -> ORB raise CvError
```

### VideoCapture（摄像头/视频文件）

```moonbit
test "VideoCapture" {
  let cap = try! @cv.VideoCapture::new_from_file("video.mp4")
  // 也可用 @cv.VideoCapture::new()，再 cap.open("video.mp4")
  // 或 @cv.VideoCapture::new_from_index(0) 打开摄像头

  if try! cap.is_opened() {
    while true {
      let (ok, frame) = try! cap.read()
      if !ok {
        break
      }
      let gray = try! @cv.cvt_color(frame, @cv.COLOR_BGR2GRAY)
      let _ = gray
    }
  }
  try! cap.release()
}
```

构造与方法：

```moonbit
pub fn VideoCapture::new() -> VideoCapture raise CvError
pub fn VideoCapture::new_from_file(filename : String, api_preference? : Int = CAP_ANY) -> VideoCapture raise CvError
pub fn VideoCapture::new_from_index(index : Int, api_preference? : Int = CAP_ANY) -> VideoCapture raise CvError
pub fn open(self : VideoCapture, filename : String, api_preference? : Int = CAP_ANY) -> Bool raise CvError
pub fn is_opened(self : VideoCapture) -> Bool raise CvError
pub fn read(self : VideoCapture) -> (Bool, Mat) raise CvError
pub fn grab(self : VideoCapture) -> Bool raise CvError
pub fn get(self : VideoCapture, prop_id : Int) -> Double raise CvError
pub fn set(self : VideoCapture, prop_id : Int, value : Double) -> Bool raise CvError
pub fn release(self : VideoCapture) -> Unit raise CvError
```

## 9. 扩展 API 与类示例

当前生成范围已扩展到 **152 个模块函数 / 12 个类 / 209 个方法**（完整签名见 [api_mapping.md](api_mapping.md)）。以下为新增能力的代表性用法。

### 核心算术与矩阵运算

```moonbit
test "core ops" {
  let a = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x03\x04")
  let b = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x04\x03\x02\x01")
  let sum = try! @cv.add(a, b)
  let diff = try! @cv.absdiff(a, b)
  let mask = try! @cv.compare(a, b, @cv.CMP_LT)
  assert_eq(try! sum.to_bytes(), b"\x05\x05\x05\x05")
  assert_eq(try! diff.to_bytes(), b"\x03\x01\x01\x03")
  assert_eq(@cv.count_non_zero(mask), 2)

  let transposed = try! @cv.transpose(a)
  let rotated = try! @cv.rotate(a, @cv.ROTATE_90_CLOCKWISE)
  let n = try! @cv.norm(a)
  println("norm=\{n}, transposed rows=\{transposed.rows()}, rotated rows=\{rotated.rows()}")
}
```

### 连通域、积分图与距离变换

```moonbit
test "imgproc advanced" {
  let bin_data : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let bin = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin_data)
  let (n, labels) = try! @cv.connected_components(bin, connectivity=4)
  assert_eq(n, 2)
  assert_eq(labels.typ(), @cv.CV_32S)
  let integ = try! @cv.integral(bin)
  assert_eq(integ.rows(), 5)
  let dist = try! @cv.distance_transform(bin, @cv.DIST_L2, @cv.DIST_MASK_3)
  assert_eq(dist.typ(), @cv.CV_32F)
}
```

### 几何：轮廓近似、凸包与仿射矩阵

```moonbit
test "geometry advanced" {
  let bin_data : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let img = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin_data)
  let (contours, _) = try! @cv.find_contours(img, @cv.RETR_EXTERNAL, @cv.CHAIN_APPROX_SIMPLE)
  let contour = contours[0]
  let hull = try! @cv.convex_hull(contour)
  assert_true(try! @cv.is_contour_convex(contour))
  let approx = try! @cv.approx_poly_dp(contour, 1.0, true)
  assert_true(approx.rows() > 0)
  let dist = try! @cv.point_polygon_test(contour, { x: 1.5, y: 1.5 }, true)
  assert_true(dist > 0.0)
  let _ = hull
}
```

### 背景减除、光流参数、特征检测器与 VideoWriter

```moonbit
test "classes advanced" {
  let img = try! @cv.Mat::zeros(16, 16, @cv.CV_8UC1)
  let mog2 = try! @cv.create_background_subtractor_mog2(history=100, detect_shadows=false)
  let fg = try! mog2.apply(img)
  assert_eq(fg.rows(), 16)

  let dis = try! @cv.dis_optical_flow_create()
  try! dis.set_patch_size(12)
  assert_eq(try! dis.get_patch_size(), 12)

  let fb = try! @cv.farneback_optical_flow_create(num_levels=4, pyr_scale=0.5)
  assert_eq(try! fb.get_num_levels(), 4)

  let gftt = try! @cv.gftt_detector_create(max_corners=50)
  assert_eq(try! gftt.get_max_features(), 50)
  let kps = try! gftt.detect(img)

  let bm = try! @cv.stereo_bm_create(num_disparities=16, block_size=15)
  assert_eq(try! bm.get_block_size(), 15)

  let writer = try! @cv.VideoWriter::new()
  assert_eq(try! writer.is_opened(), false)
  try! writer.release()
  let _ = kps
}
```

说明：

- 新增类工厂名均为蛇形（如 `create_background_subtractor_mog2`、`gftt_detector_create`、`stereo_bm_create`）；`VideoWriter` 提供 `VideoWriter::new()` 与 `VideoWriter::new_from_file(filename, fourcc, fps, frame_size, is_color?)`。
- `Unsigned`/`UMat` 输出、`vector_Rect`/`vector_DMatch` 等复杂容器与 highgui 窗口交互函数尚未纳入生成范围。

## 10. 使用建议与注意事项

- **释放**：大图循环中及时 `Mat::release()` 或限制临时 Mat 数量，避免 GC 回收不及时。
- **零拷贝视图**：`Mat::from_bytes_view` 是只读视图，Mat 持有源 `Bytes` 引用直到 `release()`/被回收；需要修改或长期独立持有数据时用 `from_bytes`/`clone`。
- **错误**：失败路径统一 `CvError`，优先在边界用 `try { ... } catch { @cv.CvError(code, msg, _) => ... }` 集中处理。
- **类句柄**：`CLAHE`/`ORB`/`SIFT` 由外部对象 finalizer 回收；`VideoCapture` 建议用完显式 `release()`。
- **命名**：MoonBit 顶层函数名必须小写开头，因此 `cv2.Canny` → `@cv.canny`、`cv2.GaussianBlur` → `@cv.gaussian_blur`、`cv2.SIFT_create` → `@cv.sift_create`、`cv2.ORB_create` → `@cv.orb_create`；其余函数名与 cv2 一致。类工厂由 codegen 自动发现（`[classes.X]` 可省略 `factory`）。
- **可选 Mat 参数**：默认值为 `Mat()` 的可选参数生成为可选标签（如 `min_max_loc(src, mask? : Mat)`）；调用时省略即 None/空 Mat，传入时直接写 `mask=some_mat`（不要包 `Some`）。
- **新容器与输出**：`vector<Point>` ↔ `Array[Point]`（如 `ellipse2_poly`），`vector<vector<Point>>` ↔ `Array[Array[Point]]`（生成器/运行时已支持输入输出容器）；`Size`/`Point2f` 输出映射为对应 MoonBit 结构体。
- **仅 native**：本包只支持 MoonBit native（Windows MSVC x64），不支持 wasm/js。
- 所有函数/类/方法/构造的精确签名和默认值以自动生成的 [api_mapping.md](api_mapping.md) 为准。
