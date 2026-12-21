///|
/// 白色端面圆边检测结果（原图坐标）。
struct CircleF {
  x : Double
  y : Double
  r : Double
}

///|
fn read_f32_le(bytes : Bytes, offset : Int) -> Double {
  let b0 = bytes.at(offset).to_int()
  let b1 = bytes.at(offset + 1).to_int()
  let b2 = bytes.at(offset + 2).to_int()
  let b3 = bytes.at(offset + 3).to_int()
  let bits = b0.lor(b1.shl(8)).lor(b2.shl(16)).lor(b3.shl(24))
  Float::reinterpret_from_int(bits).to_double()
}

///|
/// HoughCircles 的 C++/cv2 输出为 1 x N x 3 的 CV_32FC3 Mat（每项 x, y, r）。
fn parse_hough_circles(circles : @cv.Mat) -> Array[CircleF] raise @cv.CvError {
  let bytes = try! circles.to_bytes()
  let count = bytes.length() / 12
  let out : Array[CircleF] = []
  for i = 0; i < count; i = i + 1 {
    let off = i * 12
    out.push({
      x: read_f32_le(bytes, off),
      y: read_f32_le(bytes, off + 4),
      r: read_f32_le(bytes, off + 8),
    })
  }
  out
}

///|
/// 选择 x 方向最密集的一列作为目标圆柱工位，过滤左侧标签/散点误检。
fn select_target_cluster(circles : Array[CircleF]) -> Array[CircleF] {
  let n = circles.length()
  let out : Array[CircleF] = []
  if n == 0 {
    return out
  }
  let x_tol = 25.0
  let mut best_idx = 0
  let mut best_count = 0
  for i = 0; i < n; i = i + 1 {
    let mut count = 0
    for j = 0; j < n; j = j + 1 {
      let dx = circles[i].x - circles[j].x
      if dx >= -x_tol && dx <= x_tol {
        count = count + 1
      }
    }
    if count > best_count {
      best_count = count
      best_idx = i
    }
  }
  let cx = circles[best_idx].x
  for i = 0; i < n; i = i + 1 {
    let dx = circles[i].x - cx
    if dx >= -x_tol && dx <= x_tol {
      out.push(circles[i])
    }
  }
  out
}

///|
fn sort_circles_by_y(items : Array[CircleF]) -> Unit {
  let n = items.length()
  for i = 0; i < n; i = i + 1 {
    for j = i + 1; j < n; j = j + 1 {
      if items[j].y < items[i].y {
        let t = items[i]
        items[i] = items[j]
        items[j] = t
      }
    }
  }
}

///|
/// 在原图局部 ROI 上用 HoughCircles 精修白色圆边中心与半径。
fn refine_circle(
  img : @cv.Mat,
  approx : CircleF,
  scale_x : Double,
  scale_y : Double,
) -> CircleF raise @cv.CvError {
  let approx_x = approx.x * scale_x
  let approx_y = approx.y * scale_y
  let approx_r = approx.r * (scale_x + scale_y) / 2.0
  let fallback = { x: approx_x, y: approx_y, r: approx_r }
  let cx0 = (approx_x + 0.5).to_int()
  let cy0 = (approx_y + 0.5).to_int()
  let half = 240
  let x0 = if cx0 - half < 0 { 0 } else { cx0 - half }
  let y0 = if cy0 - half < 0 { 0 } else { cy0 - half }
  let x1 = if cx0 + half > img.cols() { img.cols() } else { cx0 + half }
  let y1 = if cy0 + half > img.rows() { img.rows() } else { cy0 + half }
  let w = x1 - x0
  let h = y1 - y0
  if w < 320 || h < 320 {
    return fallback
  }
  let patch = img.roi(x0, y0, w, h)
  let blur = @cv.gaussian_blur(patch, { width: 5, height: 5 }, 1.0)
  let circles_mat = @cv.hough_circles(
    blur,
    @cv.HOUGH_GRADIENT,
    1.2,
    60.0,
    param1=100.0,
    param2=40.0,
    min_radius=150,
    max_radius=178,
  )
  let cs = parse_hough_circles(circles_mat)
  let local_cx = (cx0 - x0).to_double()
  let local_cy = (cy0 - y0).to_double()
  let mut best = fallback
  let mut best_dist = 1.0e30
  for i = 0; i < cs.length(); i = i + 1 {
    let dx = cs[i].x - local_cx
    let dy = cs[i].y - local_cy
    let d = dx * dx + dy * dy
    if d < best_dist {
      best_dist = d
      best = {
        x: cs[i].x + x0.to_double(),
        y: cs[i].y + y0.to_double(),
        r: cs[i].r,
      }
    }
  }
  if best_dist > 10000.0 {
    return fallback
  }
  best
}

///|
/// 在两阶段检测中定位所有圆柱端面“白色部分圆边”：
/// 1) 1/8 缩放全图 HoughCircles 找候选（白色圆盘边缘半径约 20~22 px）；
/// 2) 按 x 聚类到中心工位列，按 y 排序；
/// 3) 每个候选裁原图 ROI，再以全分辨率 HoughCircles 精修中心和半径。
fn detect_white_edges(img : @cv.Mat) -> Array[CircleF] raise @cv.CvError {
  let orig_w = img.cols()
  let orig_h = img.rows()
  let small_w = 1024
  let small_h = (orig_h * small_w + orig_w / 2) / orig_w
  let small = @cv.resize(
    img,
    { width: small_w, height: small_h },
    interpolation=@cv.INTER_AREA,
  )
  let blur = @cv.gaussian_blur(small, { width: 3, height: 3 }, 1.0)
  let circles_mat = @cv.hough_circles(
    blur,
    @cv.HOUGH_GRADIENT,
    1.2,
    150.0,
    param1=100.0,
    param2=28.0,
    min_radius=16,
    max_radius=23,
  )
  let all = parse_hough_circles(circles_mat)
  let targets = select_target_cluster(all)
  sort_circles_by_y(targets)
  let scale_x = orig_w.to_double() / small_w.to_double()
  let scale_y = orig_h.to_double() / small_h.to_double()
  let refined : Array[CircleF] = []
  for i = 0; i < targets.length(); i = i + 1 {
      refined.push(refine_circle(img, targets[i], scale_x, scale_y))
  }
  refined
}

///|
fn draw_circle_on(
  canvas : @cv.Mat,
  cx : Int,
  cy : Int,
  radius : Int,
  color : @cv.Scalar,
  thickness : Int,
) -> Unit raise @cv.CvError {
  let _ = @cv.circle(
    canvas,
    { x: cx, y: cy },
    radius,
    color,
    thickness=thickness,
  )
}

///|
fn draw_label(
  canvas : @cv.Mat,
  text : String,
  x : Int,
  y : Int,
  color : @cv.Scalar,
) -> Unit raise @cv.CvError {
  let _ = @cv.put_text(
    canvas,
    text,
    { x: x, y: y },
    @cv.FONT_HERSHEY_SIMPLEX,
    0.6,
    color,
    thickness=2,
  )
}

///|
fn clamp_int(v : Int, lo : Int, hi : Int) -> Int {
  if v < lo { lo } else if v > hi { hi } else { v }
}

///|
fn make_overlay(img : @cv.Mat, circles : Array[CircleF]) -> @cv.Mat raise @cv.CvError {
  let orig_w = img.cols()
  let orig_h = img.rows()
  let small_w = 1024
  let small_h = (orig_h * small_w + orig_w / 2) / orig_w
  let small = @cv.resize(
    img,
    { width: small_w, height: small_h },
    interpolation=@cv.INTER_AREA,
  )
  let canvas = @cv.cvt_color(small, @cv.COLOR_GRAY2BGR)
  let scale_x = orig_w.to_double() / small_w.to_double()
  let scale_y = orig_h.to_double() / small_h.to_double()
  let scale_r = (scale_x + scale_y) / 2.0
  let green : @cv.Scalar = { v0: 0.0, v1: 255.0, v2: 0.0, v3: 0.0 }
  let yellow : @cv.Scalar = { v0: 0.0, v1: 255.0, v2: 255.0, v3: 0.0 }
  for i = 0; i < circles.length(); i = i + 1 {
    let c = circles[i]
    let sx = (c.x / scale_x + 0.5).to_int()
    let sy = (c.y / scale_y + 0.5).to_int()
    let sr = (c.r / scale_r + 0.5).to_int()
    draw_circle_on(canvas, sx, sy, sr, green, 2)
    let label = "#" + (i + 1).to_string()
    let tx = if sx + sr + 6 < small_w { sx + sr + 6 } else { sx - sr - 34 }
    let ty = clamp_int(sy, 20, small_h - 8)
    draw_label(canvas, label, tx, ty, yellow)
  }
  canvas
}

///|
fn make_contact_sheet(
  img : @cv.Mat,
  circles : Array[CircleF],
) -> @cv.Mat raise @cv.CvError {
  let tile = 560
  let half = tile / 2
  let green : @cv.Scalar = { v0: 0.0, v1: 255.0, v2: 0.0, v3: 0.0 }
  let yellow : @cv.Scalar = { v0: 0.0, v1: 255.0, v2: 255.0, v3: 0.0 }
  let max_x = img.cols() - tile
  let max_y = img.rows() - tile
  let tiles : Array[@cv.Mat] = []
  for i = 0; i < 16; i = i + 1 {
    if i < circles.length() {
      let c = circles[i]
      let cx = (c.x + 0.5).to_int()
      let cy = (c.y + 0.5).to_int()
      let x0 = clamp_int(cx - half, 0, max_x)
      let y0 = clamp_int(cy - half, 0, max_y)
      let crop = img.roi(x0, y0, tile, tile)
      let tile_bgr = @cv.cvt_color(crop, @cv.COLOR_GRAY2BGR)
      let lx = cx - x0
      let ly = cy - y0
      let lr = (c.r + 0.5).to_int()
      draw_circle_on(tile_bgr, lx, ly, lr, green, 3)
      draw_label(tile_bgr, "#" + (i + 1).to_string(), 12, 32, yellow)
      tiles.push(tile_bgr)
    } else {
      tiles.push(@cv.Mat::zeros(tile, tile, @cv.CV_8UC3))
    }
  }
  let row0 = @cv.hconcat([tiles[0], tiles[1], tiles[2], tiles[3]])
  let row1 = @cv.hconcat([tiles[4], tiles[5], tiles[6], tiles[7]])
  let row2 = @cv.hconcat([tiles[8], tiles[9], tiles[10], tiles[11]])
  let row3 = @cv.hconcat([tiles[12], tiles[13], tiles[14], tiles[15]])
  @cv.vconcat([row0, row1, row2, row3])
}
