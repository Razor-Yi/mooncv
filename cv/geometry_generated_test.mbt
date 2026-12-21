///|
test "generated geometry: bounding_rect / contour_area / arc_length" {
  let bin : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let img = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin)
  let rect = try! @cv.bounding_rect(img)
  assert_eq(rect.x, 1)
  assert_eq(rect.y, 1)
  assert_eq(rect.width, 2)
  assert_eq(rect.height, 2)
  let (contours, _) = try! @cv.find_contours(
    img,
    @cv.RETR_EXTERNAL,
    @cv.CHAIN_APPROX_SIMPLE,
  )
  assert_eq(contours.length(), 1)
  let area = try! @cv.contour_area(contours[0])
  assert_eq(area, 1.0)
  let length = try! @cv.arc_length(contours[0], true)
  assert_eq(length, 4.0)
}

///|
test "generated core: min_max_loc returns (minVal, maxVal, minLoc, maxLoc)" {
  let data : Bytes = b"\x03\x01\x04\x01"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, data)
  let (minv, maxv, minloc, maxloc) = try! @cv.min_max_loc(img)
  assert_eq(minv, 1.0)
  assert_eq(maxv, 4.0)
  assert_eq(minloc.x, 1)
  assert_eq(minloc.y, 0)
  assert_eq(maxloc.x, 0)
  assert_eq(maxloc.y, 1)
}

///|
test "generated geometry: min_enclosing_circle returns Point2f and Double" {
  let data : Bytes = b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x20\x41\x00\x00\x00\x00"
  let pts = try! @cv.Mat::from_bytes(2, 1, @cv.CV_32FC2, data)
  let (center, radius) = try! @cv.min_enclosing_circle(pts)
  assert_true(center.x > 4.99 && center.x < 5.01)
  assert_true(center.y > -0.01 && center.y < 0.01)
  assert_true(radius > 4.99 && radius < 5.01)
}
