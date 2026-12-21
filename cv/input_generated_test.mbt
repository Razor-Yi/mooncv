///|
test "generated core: merge(Array[Mat]) roundtrip with split" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let parts = try! @cv.split(img)
  let merged = try! @cv.merge(parts)
  assert_eq(merged.rows(), 2)
  assert_eq(merged.cols(), 2)
  assert_eq(merged.channels(), 3)
  assert_eq(try! merged.to_bytes(), data)
}

///|
test "generated imgcodecs: imencode accepts params array" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let buf = try! @cv.imencode(".png", img, params=[@cv.IMWRITE_PNG_COMPRESSION, 0])
  assert_true(buf.length() > 0)
  let encoded = try! @cv.Mat::from_bytes(1, buf.length(), @cv.CV_8UC1, buf)
  let decoded = try! @cv.imdecode(encoded, @cv.IMREAD_COLOR_BGR)
  assert_eq(try! decoded.to_bytes(), data)
  let path = "_m2_params_test.png"
  try! @cv.imwrite(path, img, params=[])
  let back = try! @cv.imread(path)
  assert_eq(try! back.to_bytes(), data)
}

///|
test "generated geometry: get_rotation_matrix2_d with Point2f" {
  let center : @cv.Point2f = { x: 0.0, y: 0.0 }
  let m = try! @cv.get_rotation_matrix2_d(center, 90.0, 1.0)
  assert_eq(m.rows(), 2)
  assert_eq(m.cols(), 3)
  assert_eq(m.channels(), 1)
  assert_eq(m.typ(), @cv.CV_64FC1)
}
