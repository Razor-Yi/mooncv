///|
/// 输出槽 kind，与 shim/include/mbcv_mbt_support.h 中的 enum mbt_kind 保持一致。
const KIND_MAT : Int = 1

///|
const KIND_BYTES : Int = 3

///|
/// 从信封中取出错误信息（调用方随后必须 raw_result_delete(res)）。
fn take_error(res : RawResult) -> CvError {
  let code = raw_result_err_code(res)
  let message = raw_result_err_message(res)
  let func = raw_result_err_func(res)
  CvError(code, message, func)
}

///|
/// 失败路径：先取错误再删信封，保证不泄漏。
fn fail_from(res : RawResult) -> Unit raise CvError {
  let err = take_error(res)
  raw_result_delete(res)
  raise err
}

///|
/// 期望槽 0 是一个 Mat 输出。
fn expect_mat(res : RawResult) -> Mat raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(-1, "internal error: missing Mat output slot 0", "ffi.expect_mat")
  }
  let out = raw_result_take_mat(res, 0)
  raw_result_delete(res)
  out
}

///|
/// 期望调用无输出（成功即 Unit）。
fn expect_unit(res : RawResult) -> Unit raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  raw_result_delete(res)
}

///|
const KIND_I64 : Int = 5

///|
const KIND_OBJECT : Int = 9

///|
const KIND_STRING : Int = 4

///|
const KIND_F64_ARRAY : Int = 7

///|
const KIND_KEYPOINT_ARRAY : Int = 8

///|
const KIND_POINT_ARRAY : Int = 10

///|
const KIND_CONTOURS_ARRAY : Int = 11

///|
const KIND_MAT_ARRAY : Int = 2

///|
const KIND_F64 : Int = 6

///|
/// 期望 (Double, Mat) 两个输出槽（如 threshold）。
fn expect_f64_mat(res : RawResult) -> (Double, Mat) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64 || raw_result_kind(res, 1) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(
      -1,
      "internal error: expected (Double, Mat) output slots",
      "ffi.expect_f64_mat",
    )
  }
  let a = raw_result_take_f64(res, 0)
  let b = raw_result_take_mat(res, 1)
  raw_result_delete(res)
  (a, b)
}

///|
/// 期望槽 slot 是一个 Mat 数组输出，逐个取出元素后释放信封。
fn take_mat_array_slot(res : RawResult, slot : Int) -> Array[Mat] {
  let n = raw_result_len(res, slot)
  let arr : Array[Mat] = []
  for i = 0; i < n; i = i + 1 {
    arr.push(raw_result_array_take(res, slot, i))
  }
  arr
}

///|
/// 期望槽 0 是一个 Mat 数组输出（如 split）。
fn expect_mat_array(res : RawResult) -> Array[Mat] raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_MAT_ARRAY {
    raw_result_delete(res)
    raise CvError(
      -1,
      "internal error: expected Mat array output slot 0",
      "ffi.expect_mat_array",
    )
  }
  let out = take_mat_array_slot(res, 0)
  raw_result_delete(res)
  out
}

///|
/// 期望 (Array[Mat], Mat) 两个输出槽（如 findContours）。
fn expect_mat_array_mat(res : RawResult) -> (Array[Mat], Mat) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_MAT_ARRAY || raw_result_kind(res, 1) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(
      -1,
      "internal error: expected (Mat array, Mat) output slots",
      "ffi.expect_mat_array_mat",
    )
  }
  let arr = take_mat_array_slot(res, 0)
  let hierarchy = raw_result_take_mat(res, 1)
  raw_result_delete(res)
  (arr, hierarchy)
}

///|
/// 期望槽 0 是一个 Bytes 输出。
fn expect_bytes(res : RawResult) -> Bytes raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_BYTES {
    raw_result_delete(res)
    raise CvError(-1, "internal error: missing Bytes output slot 0", "ffi.expect_bytes")
  }
  let out = raw_result_take_bytes(res, 0)
  raw_result_delete(res)
  out
}

///|
fn expect_point(res : RawResult) -> Point raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 || raw_result_kind(res, 1) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Point output slots", "ffi.expect_point")
  }
  let x = raw_result_take_i64(res, 0).to_int()
  let y = raw_result_take_i64(res, 1).to_int()
  raw_result_delete(res)
  { x: x, y: y }
}

///|
fn expect_rect(res : RawResult) -> Rect raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 ||
    raw_result_kind(res, 1) != KIND_I64 ||
    raw_result_kind(res, 2) != KIND_I64 ||
    raw_result_kind(res, 3) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Rect output slots", "ffi.expect_rect")
  }
  let x = raw_result_take_i64(res, 0).to_int()
  let y = raw_result_take_i64(res, 1).to_int()
  let w = raw_result_take_i64(res, 2).to_int()
  let h = raw_result_take_i64(res, 3).to_int()
  raw_result_delete(res)
  { x: x, y: y, width: w, height: h }
}

///|
fn expect_minmax(res : RawResult) -> (Double, Double, Point, Point) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64 ||
    raw_result_kind(res, 1) != KIND_F64 ||
    raw_result_kind(res, 2) != KIND_I64 ||
    raw_result_kind(res, 3) != KIND_I64 ||
    raw_result_kind(res, 4) != KIND_I64 ||
    raw_result_kind(res, 5) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected minMaxLoc output slots", "ffi.expect_minmax")
  }
  let minv = raw_result_take_f64(res, 0)
  let maxv = raw_result_take_f64(res, 1)
  let minx = raw_result_take_i64(res, 2).to_int()
  let miny = raw_result_take_i64(res, 3).to_int()
  let maxx = raw_result_take_i64(res, 4).to_int()
  let maxy = raw_result_take_i64(res, 5).to_int()
  raw_result_delete(res)
  (minv, maxv, { x: minx, y: miny }, { x: maxx, y: maxy })
}

///|
fn expect_f64(res : RawResult) -> Double raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Double output slot 0", "ffi.expect_f64")
  }
  let out = raw_result_take_f64(res, 0)
  raw_result_delete(res)
  out
}

///|
fn build_mat_list(items : Array[Mat]) -> MatList {
  let list = raw_mat_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    raw_mat_list_push(list, items[i])
  }
  list
}

///|
fn free_mat_list(list : MatList) -> Unit {
  raw_mat_list_delete(list)
}

///|
fn build_int_list(items : Array[Int]) -> IntList {
  let list = raw_int_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    raw_int_list_push(list, items[i])
  }
  list
}

///|
fn free_int_list(list : IntList) -> Unit {
  raw_int_list_delete(list)
}

///|
fn expect_moments(res : RawResult) -> Moments raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64_ARRAY {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Moments output slot", "ffi.expect_moments")
  }
  let m00 = raw_result_f64_array_at(res, 0, 0)
  let m10 = raw_result_f64_array_at(res, 0, 1)
  let m01 = raw_result_f64_array_at(res, 0, 2)
  let m20 = raw_result_f64_array_at(res, 0, 3)
  let m11 = raw_result_f64_array_at(res, 0, 4)
  let m02 = raw_result_f64_array_at(res, 0, 5)
  let m30 = raw_result_f64_array_at(res, 0, 6)
  let m21 = raw_result_f64_array_at(res, 0, 7)
  let m12 = raw_result_f64_array_at(res, 0, 8)
  let m03 = raw_result_f64_array_at(res, 0, 9)
  let mu20 = raw_result_f64_array_at(res, 0, 10)
  let mu11 = raw_result_f64_array_at(res, 0, 11)
  let mu02 = raw_result_f64_array_at(res, 0, 12)
  let mu30 = raw_result_f64_array_at(res, 0, 13)
  let mu21 = raw_result_f64_array_at(res, 0, 14)
  let mu12 = raw_result_f64_array_at(res, 0, 15)
  let mu03 = raw_result_f64_array_at(res, 0, 16)
  let nu20 = raw_result_f64_array_at(res, 0, 17)
  let nu11 = raw_result_f64_array_at(res, 0, 18)
  let nu02 = raw_result_f64_array_at(res, 0, 19)
  let nu30 = raw_result_f64_array_at(res, 0, 20)
  let nu21 = raw_result_f64_array_at(res, 0, 21)
  let nu12 = raw_result_f64_array_at(res, 0, 22)
  let nu03 = raw_result_f64_array_at(res, 0, 23)
  raw_result_delete(res)
  { m00: m00, m10: m10, m01: m01, m20: m20, m11: m11, m02: m02, m30: m30, m21: m21, m12: m12, m03: m03, mu20: mu20, mu11: mu11, mu02: mu02, mu30: mu30, mu21: mu21, mu12: mu12, mu03: mu03, nu20: nu20, nu11: nu11, nu02: nu02, nu30: nu30, nu21: nu21, nu12: nu12, nu03: nu03 }
}

///|
fn expect_bool(res : RawResult) -> Bool raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Bool output slot 0", "ffi.expect_bool")
  }
  let v = raw_result_take_i64(res, 0).to_int()
  raw_result_delete(res)
  v != 0
}

///|
fn expect_optional_mat(res : RawResult) -> Mat? raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  let out : Mat? = if raw_result_kind(res, 0) == KIND_MAT {
    Some(raw_result_take_mat(res, 0))
  } else {
    None
  }
  raw_result_delete(res)
  out
}

///|
/// 期望 (KeyPoint 数组, Mat 描述子) 两个输出槽（SIFT::detectAndCompute）。
fn expect_keypoints_mat(res : RawResult) -> (Array[KeyPoint], Mat) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_KEYPOINT_ARRAY || raw_result_kind(res, 1) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected (KeyPoint array, Mat) output slots", "ffi.expect_keypoints_mat")
  }
  let n = raw_result_len(res, 0)
  let keypoints : Array[KeyPoint] = []
  for i = 0; i < n; i = i + 1 {
    keypoints.push({
      x: raw_result_keypoint_field(res, 0, i, 0),
      y: raw_result_keypoint_field(res, 0, i, 1),
      size: raw_result_keypoint_field(res, 0, i, 2),
      angle: raw_result_keypoint_field(res, 0, i, 3),
      response: raw_result_keypoint_field(res, 0, i, 4),
      octave: raw_result_keypoint_field(res, 0, i, 5).to_int(),
      class_id: raw_result_keypoint_field(res, 0, i, 6).to_int(),
    })
  }
  let descriptors = raw_result_take_mat(res, 1)
  raw_result_delete(res)
  (keypoints, descriptors)
}

///|
fn build_float_list(items : Array[Float]) -> FloatList {
  let list = raw_float_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    raw_float_list_push(list, items[i])
  }
  list
}

///|
fn free_float_list(list : FloatList) -> Unit {
  raw_float_list_delete(list)
}

///|
fn expect_int(res : RawResult) -> Int raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Int output slot 0", "ffi.expect_int")
  }
  let v = raw_result_take_i64(res, 0).to_int()
  raw_result_delete(res)
  v
}

///|
fn expect_keypoints(res : RawResult) -> Array[KeyPoint] raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_KEYPOINT_ARRAY {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected KeyPoint array output slot 0", "ffi.expect_keypoints")
  }
  let n = raw_result_len(res, 0)
  let keypoints : Array[KeyPoint] = []
  for i = 0; i < n; i = i + 1 {
    keypoints.push({
      x: raw_result_keypoint_field(res, 0, i, 0),
      y: raw_result_keypoint_field(res, 0, i, 1),
      size: raw_result_keypoint_field(res, 0, i, 2),
      angle: raw_result_keypoint_field(res, 0, i, 3),
      response: raw_result_keypoint_field(res, 0, i, 4),
      octave: raw_result_keypoint_field(res, 0, i, 5).to_int(),
      class_id: raw_result_keypoint_field(res, 0, i, 6).to_int(),
    })
  }
  raw_result_delete(res)
  keypoints
}

///|
fn expect_bool_mat(res : RawResult) -> (Bool, Mat) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 || raw_result_kind(res, 1) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected (Bool, Mat) output slots", "ffi.expect_bool_mat")
  }
  let ok = raw_result_take_i64(res, 0).to_int() != 0
  let m = raw_result_take_mat(res, 1)
  raw_result_delete(res)
  (ok, m)
}

///|
fn expect_string(res : RawResult) -> String raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_STRING {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected String output slot 0", "ffi.expect_string")
  }
  let out = raw_result_take_string(res, 0)
  raw_result_delete(res)
  out
}

///|
fn build_keypoint_list(items : Array[KeyPoint]) -> KeyPointList {
  let list = raw_keypoint_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    let kp = items[i]
    raw_keypoint_list_push(list, kp.x, kp.y, kp.size, kp.angle, kp.response, kp.octave, kp.class_id)
  }
  list
}

///|
fn free_keypoint_list(list : KeyPointList) -> Unit {
  raw_keypoint_list_delete(list)
}

///|
fn empty_mat() -> Mat {
  raw_mat_empty()
}

///|
fn expect_size(res : RawResult) -> Size raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 || raw_result_kind(res, 1) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Size output slots", "ffi.expect_size")
  }
  let width = raw_result_take_i64(res, 0).to_int()
  let height = raw_result_take_i64(res, 1).to_int()
  raw_result_delete(res)
  { width: width, height: height }
}

///|
fn expect_size_int(res : RawResult) -> (Size, Int) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 ||
    raw_result_kind(res, 1) != KIND_I64 ||
    raw_result_kind(res, 2) != KIND_I64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected (Size, Int) output slots", "ffi.expect_size_int")
  }
  let width = raw_result_take_i64(res, 0).to_int()
  let height = raw_result_take_i64(res, 1).to_int()
  let extra = raw_result_take_i64(res, 2).to_int()
  raw_result_delete(res)
  ({ width: width, height: height }, extra)
}

///|
fn expect_point2f(res : RawResult) -> Point2f raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64 || raw_result_kind(res, 1) != KIND_F64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Point2f output slots", "ffi.expect_point2f")
  }
  let x = raw_result_take_f64(res, 0)
  let y = raw_result_take_f64(res, 1)
  raw_result_delete(res)
  { x: x, y: y }
}

///|
fn expect_point2f_float(res : RawResult) -> (Point2f, Double) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_F64 ||
    raw_result_kind(res, 1) != KIND_F64 ||
    raw_result_kind(res, 2) != KIND_F64 {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected (Point2f, Double) output slots", "ffi.expect_point2f_float")
  }
  let x = raw_result_take_f64(res, 0)
  let y = raw_result_take_f64(res, 1)
  let r = raw_result_take_f64(res, 2)
  raw_result_delete(res)
  ({ x: x, y: y }, r)
}

///|
fn expect_points(res : RawResult) -> Array[Point] raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_POINT_ARRAY {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected Point array output slot 0", "ffi.expect_points")
  }
  let n = raw_result_len(res, 0)
  let points : Array[Point] = []
  for i = 0; i < n; i = i + 1 {
    points.push({
      x: raw_result_point_field(res, 0, i, 0),
      y: raw_result_point_field(res, 0, i, 1),
    })
  }
  raw_result_delete(res)
  points
}

///|
fn expect_contours(res : RawResult) -> Array[Array[Point]] raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_CONTOURS_ARRAY {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected contours output slot 0", "ffi.expect_contours")
  }
  let n = raw_result_len(res, 0)
  let contours : Array[Array[Point]] = []
  for ci = 0; ci < n; ci = ci + 1 {
    let m = raw_result_contour_len(res, 0, ci)
    let contour : Array[Point] = []
    for pi = 0; pi < m; pi = pi + 1 {
      contour.push({
        x: raw_result_contour_point_field(res, 0, ci, pi, 0),
        y: raw_result_contour_point_field(res, 0, ci, pi, 1),
      })
    }
    contours.push(contour)
  }
  raw_result_delete(res)
  contours
}

///|
fn build_point_list(items : Array[Point]) -> PointList {
  let list = raw_point_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    raw_point_list_push(list, items[i].x, items[i].y)
  }
  list
}

///|
fn free_point_list(list : PointList) -> Unit {
  raw_point_list_delete(list)
}

///|
fn build_contours_list(items : Array[Array[Point]]) -> ContoursList {
  let list = raw_contours_list_new()
  for i = 0; i < items.length(); i = i + 1 {
    raw_contours_list_begin(list)
    let contour = items[i]
    for j = 0; j < contour.length(); j = j + 1 {
      raw_contours_list_push_point(list, contour[j].x, contour[j].y)
    }
  }
  list
}

///|
fn free_contours_list(list : ContoursList) -> Unit {
  raw_contours_list_delete(list)
}

///|
/// 期望 (Int, Mat) 两个输出槽（如 connectedComponents 返回 (labels_count, labels)）。
fn expect_int_mat(res : RawResult) -> (Int, Mat) raise CvError {
  if raw_result_status(res) != 0 {
    fail_from(res)
  }
  if raw_result_kind(res, 0) != KIND_I64 || raw_result_kind(res, 1) != KIND_MAT {
    raw_result_delete(res)
    raise CvError(-1, "internal error: expected (Int, Mat) output slots", "ffi.expect_int_mat")
  }
  let n = raw_result_take_i64(res, 0).to_int()
  let m = raw_result_take_mat(res, 1)
  raw_result_delete(res)
  (n, m)
}
