///|
/// 对应的 cv2 用法：cv2.Mat / numpy.ndarray。这里用 MoonBit 外部对象 Mat 承载。

///|
pub fn Mat::new(rows : Int, cols : Int, typ : MatType) -> Mat raise CvError {
  expect_mat(raw_mat_new(rows, cols, typ))
}

///|
pub fn Mat::zeros(rows : Int, cols : Int, typ : MatType) -> Mat raise CvError {
  expect_mat(raw_mat_zeros(rows, cols, typ))
}

///|
/// 从 MoonBit Bytes 构造 Mat（拷贝数据，Mat 不引用 MoonBit 缓冲）。
pub fn Mat::from_bytes(
  rows : Int,
  cols : Int,
  typ : MatType,
  data : Bytes,
) -> Mat raise CvError {
  expect_mat(raw_mat_from_bytes(rows, cols, typ, data, data.length()))
}

///|
/// 零拷贝视图：Mat 直接引用 `data` 的底层内存，并持有 `data` 的引用直到 Mat 被 `release()` 或回收。
/// 因为 MoonBit Bytes 不可变，该 Mat 应作为只读输入使用；对数据有所有权需求时用 `from_bytes`。
pub fn Mat::from_bytes_view(
  rows : Int,
  cols : Int,
  typ : MatType,
  data : Bytes,
) -> Mat raise CvError {
  expect_mat(raw_mat_from_bytes_view(rows, cols, typ, data, data.length()))
}

///|
pub fn Mat::rows(self : Mat) -> Int {
  raw_mat_rows(self)
}

///|
pub fn Mat::cols(self : Mat) -> Int {
  raw_mat_cols(self)
}

///|
pub fn Mat::channels(self : Mat) -> Int {
  raw_mat_channels(self)
}

///|
pub fn Mat::typ(self : Mat) -> MatType {
  raw_mat_type(self)
}

///|
pub fn Mat::is_empty(self : Mat) -> Bool {
  raw_mat_is_empty(self) != 0
}

///|
pub fn Mat::byte_len(self : Mat) -> Int64 {
  raw_mat_byte_len(self)
}

///|
/// 把 Mat 的像素数据拷贝成 MoonBit Bytes（非连续时 shim 内先 clone）。
pub fn Mat::to_bytes(self : Mat) -> Bytes raise CvError {
  expect_bytes(raw_mat_to_bytes(self))
}

///|
/// 深拷贝。
pub fn Mat::clone(self : Mat) -> Mat raise CvError {
  expect_mat(raw_mat_clone(self))
}

///|
/// 裁剪 ROI 并深拷贝：从 (x, y) 起取 `width x height` 区域。
pub fn Mat::roi(self : Mat, x : Int, y : Int, width : Int, height : Int) -> Mat raise CvError {
  expect_mat(raw_mat_roi(self, x, y, width, height))
}

///|
/// 释放底层像素数据（句柄保留，rows/cols 变为 0）。
pub fn Mat::release(self : Mat) -> Unit {
  raw_mat_release(self)
}
