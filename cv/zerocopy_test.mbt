///|
fn make_borrowed_view() -> Mat raise CvError {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  @cv.Mat::from_bytes_view(2, 2, @cv.CV_8UC3, data)
}

///|
test "zero-copy view over MoonBit Bytes keeps source alive" {
  let m = try! make_borrowed_view()
  let tmp = try! @cv.Mat::zeros(64, 64, @cv.CV_8UC1)
  assert_eq(tmp.rows(), 64)
  let gray = try! @cv.cvt_color(m, @cv.COLOR_BGR2GRAY)
  assert_eq(try! gray.to_bytes(), b"\x02\x05\x08\x0b")
  assert_eq(try! m.to_bytes(), b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c")
  m.release()
  assert_true(m.is_empty())
}
