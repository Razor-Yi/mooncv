///|
test "geometry ext: contour helpers" {
  let bin : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let img = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin)
  let (contours, _) = try! @cv.find_contours(
    img,
    @cv.RETR_EXTERNAL,
    @cv.CHAIN_APPROX_SIMPLE,
  )
  assert_eq(contours.length(), 1)
  let contour = contours[0]
  let hull = try! @cv.convex_hull(contour)
  assert_true(hull.rows() > 0)
  assert_true(try! @cv.is_contour_convex(contour))
  let approx = try! @cv.approx_poly_dp(contour, 1.0, true)
  assert_true(approx.rows() > 0)
  let approx4 = try! @cv.approx_poly_n(contour, 4)
  assert_true(approx4.rows() > 0)
  let dist = try! @cv.point_polygon_test(contour, { x: 1.5, y: 1.5 }, true)
  assert_true(dist > 0.0)
  let same = try! @cv.match_shapes(contour, contour, @cv.CONTOURS_MATCH_I1, 0.0)
  assert_true(same < 1.0e-6)

  let line = try! @cv.fit_line(contour, @cv.DIST_L2, 0.0, 0.01, 0.01)
  assert_true(line.rows() > 0)

  let (tri_area, triangle) = try! @cv.min_enclosing_triangle(contour)
  assert_true(tri_area > 0.0)
  assert_true(triangle.rows() > 0)

  // minEnclosingConvexPolygon OpenCV 5 要求 CV_32FC2 点集
  let square_pts = try! @cv.Mat::from_bytes(
    4,
    1,
    @cv.CV_32FC2,
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x80\x40\x00\x00\x80\x40\x00\x00\x80\x40\x00\x00\x80\x40\x00\x00\x00\x00",
  )
  let (poly_score, polygon) = try! @cv.min_enclosing_convex_polygon(square_pts, 4)
  assert_true(poly_score > 0.0)
  assert_true(polygon.rows() > 0)
}

///|
test "geometry ext: affine transform" {
  let src = try! @cv.Mat::from_bytes(
    3,
    1,
    @cv.CV_32FC2,
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x80\x3f\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x80\x3f",
  )
  let dst = try! @cv.Mat::from_bytes(
    3,
    1,
    @cv.CV_32FC2,
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x40\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x40",
  )
  let affine = try! @cv.get_affine_transform(src, dst)
  assert_eq(affine.rows(), 2)
  assert_eq(affine.cols(), 3)
  let inv = try! @cv.invert_affine_transform(affine)
  assert_eq(inv.rows(), 2)
  assert_eq(inv.cols(), 3)
  let mapped = try! @cv.transform(src, affine)
  assert_eq(mapped.rows(), 3)
}
