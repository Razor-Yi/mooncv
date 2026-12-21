///|
test "generated core: convertScaleAbs" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let out = try! @cv.convertScaleAbs(img, alpha=2.0, beta=1.0)
  assert_eq(out.rows(), 2)
  assert_eq(out.cols(), 2)
  assert_eq(out.channels(), 3)
  assert_eq(try! out.to_bytes(), b"\x03\x05\x07\x09\x0b\x0d\x0f\x11\x13\x15\x17\x19")
}

///|
test "generated core: copyMakeBorder" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let out = try! @cv.copyMakeBorder(img, 1, 1, 1, 1, @cv.BORDER_CONSTANT)
  assert_eq(out.rows(), 4)
  assert_eq(out.cols(), 4)
  assert_eq(out.channels(), 3)
  assert_eq(
    try! out.to_bytes(),
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x01\x02\x03\x04\x05\x06\x00\x00\x00\x00\x00\x00\x07\x08\x09\x0a\x0b\x0c\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00",
  )
}
