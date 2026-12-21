///|
test "generated core: convert_scale_abs" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let out = try! @cv.convert_scale_abs(img, alpha=2.0, beta=1.0)
  assert_eq(out.rows(), 2)
  assert_eq(out.cols(), 2)
  assert_eq(out.channels(), 3)
  assert_eq(try! out.to_bytes(), b"\x03\x05\x07\x09\x0b\x0d\x0f\x11\x13\x15\x17\x19")
}

///|
test "generated core: copy_make_border" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let out = try! @cv.copy_make_border(img, 1, 1, 1, 1, @cv.BORDER_CONSTANT)
  assert_eq(out.rows(), 4)
  assert_eq(out.cols(), 4)
  assert_eq(out.channels(), 3)
  assert_eq(
    try! out.to_bytes(),
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x01\x02\x03\x04\x05\x06\x00\x00\x00\x00\x00\x00\x07\x08\x09\x0a\x0b\x0c\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00",
  )
}

///|
test "generated core: min_max_loc optional mask Some(mask)" {
  let data : Bytes = b"\x03\x01\x04\x01"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, data)
  let mask_data : Bytes = b"\xff\x00\x00\x00"
  let mask = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, mask_data)
  let (minv, maxv, minloc, maxloc) = try! @cv.min_max_loc(img, mask=mask)
  assert_eq(minv, 3.0)
  assert_eq(maxv, 3.0)
  assert_eq(minloc.x, 0)
  assert_eq(minloc.y, 0)
  assert_eq(maxloc.x, 0)
  assert_eq(maxloc.y, 0)
}
