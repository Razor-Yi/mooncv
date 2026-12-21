///|
test "generated core: split returns Array[Mat]" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let parts = try! @cv.split(img)
  assert_eq(parts.length(), 3)
  assert_eq(parts[0].rows(), 2)
  assert_eq(parts[0].cols(), 2)
  assert_eq(parts[0].channels(), 1)
  assert_eq(try! parts[0].to_bytes(), b"\x01\x04\x07\x0a")
  assert_eq(try! parts[1].to_bytes(), b"\x02\x05\x08\x0b")
  assert_eq(try! parts[2].to_bytes(), b"\x03\x06\x09\x0c")
}

///|
test "generated imgproc: find_contours returns (Array[Mat], Mat)" {
  let bin : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let img = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin)
  let (contours, hierarchy) = try! @cv.find_contours(
    img,
    @cv.RETR_EXTERNAL,
    @cv.CHAIN_APPROX_SIMPLE,
  )
  assert_eq(contours.length(), 1)
  assert_eq(contours[0].rows(), 4)
  assert_eq(contours[0].channels(), 2)
  assert_eq(contours[0].typ(), @cv.CV_32SC2)
  assert_eq(hierarchy.rows(), 1)
  assert_eq(hierarchy.cols(), 1)
  assert_eq(hierarchy.channels(), 4)
  assert_eq(hierarchy.typ(), @cv.CV_32SC4)
  assert_eq(
    try! hierarchy.to_bytes(),
    b"\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff",
  )
}
