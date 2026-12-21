///|
test "generated: cvt_color and threshold" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let gray = try! @cv.cvt_color(img, @cv.COLOR_BGR2GRAY)
  assert_eq(gray.rows(), 2)
  assert_eq(gray.cols(), 2)
  assert_eq(gray.channels(), 1)
  assert_eq(try! gray.to_bytes(), b"\x02\x05\x08\x0b")
  let (ret, binary) = try! @cv.threshold(gray, 5.0, 255.0, @cv.THRESH_BINARY)
  assert_eq(ret, 5.0)
  assert_eq(binary.rows(), 2)
  assert_eq(binary.cols(), 2)
  assert_eq(binary.channels(), 1)
  assert_eq(try! binary.to_bytes(), b"\x00\x00\xff\xff")
}

///|
test "generated: resize / gaussian_blur / canny / morphology" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let dsize : @cv.Size = { width: 4, height: 4 }
  let up = try! @cv.resize(img, dsize)
  assert_eq(up.rows(), 4)
  assert_eq(up.cols(), 4)
  assert_eq(up.channels(), 3)
  let ksize : @cv.Size = { width: 3, height: 3 }
  let blurred = try! @cv.gaussian_blur(img, ksize, 1.0)
  assert_eq(blurred.rows(), 2)
  assert_eq(blurred.channels(), 3)
  assert_eq(
    try! blurred.to_bytes(),
    b"\x06\x07\x08\x06\x07\x08\x05\x06\x07\x05\x06\x07",
  )
  let gray = try! @cv.cvt_color(img, @cv.COLOR_BGR2GRAY)
  let edges = try! @cv.canny(gray, 10.0, 30.0)
  assert_eq(edges.rows(), 2)
  assert_eq(edges.channels(), 1)
  assert_eq(try! edges.to_bytes(), b"\x00\xff\xff\x00")
  let kernel = try! @cv.get_structuring_element(@cv.MORPH_RECT, ksize)
  assert_eq(kernel.rows(), 3)
  assert_eq(kernel.cols(), 3)
  assert_eq(try! kernel.to_bytes(), b"\x01\x01\x01\x01\x01\x01\x01\x01\x01")
  let dilated = try! @cv.dilate(img, kernel)
  assert_eq(
    try! dilated.to_bytes(),
    b"\x0a\x0b\x0c\x0a\x0b\x0c\x0a\x0b\x0c\x0a\x0b\x0c",
  )
  let blurred2 = try! @cv.blur(img, ksize)
  assert_eq(blurred2.rows(), 2)
}

///|
test "generated: cvt_color invalid code raises CvError" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let failed = try {
    let _ = @cv.cvt_color(img, 999999)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}

///|
test "generated imgproc: ellipse2_poly point array output" {
  let center : @cv.Point = { x: 10, y: 10 }
  let axes : @cv.Size = { width: 10, height: 5 }
  let pts = try! @cv.ellipse2_poly(center, axes, 0, 0, 360, 90)
  assert_true(pts.length() >= 4)
  assert_eq(pts[0].x, 20)
  assert_eq(pts[0].y, 10)
}

///|
test "generated imgproc: get_text_size returns Size and baseline" {
  let (sz, baseline) = try! @cv.get_text_size("Hello", @cv.FONT_HERSHEY_SIMPLEX, 1.0, 1)
  assert_true(sz.width > 0)
  assert_true(sz.height > 0)
  assert_true(baseline >= 0)
}
