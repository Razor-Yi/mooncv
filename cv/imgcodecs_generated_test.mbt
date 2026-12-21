///|
test "generated imgcodecs: imencode + imdecode roundtrip" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let buf = try! @cv.imencode(".png", img)
  assert_true(buf.length() > 0)
  let encoded = try! @cv.Mat::from_bytes(1, buf.length(), @cv.CV_8UC1, buf)
  let decoded = try! @cv.imdecode(encoded, @cv.IMREAD_COLOR_BGR)
  assert_eq(decoded.rows(), 2)
  assert_eq(decoded.cols(), 2)
  assert_eq(decoded.channels(), 3)
  assert_eq(try! decoded.to_bytes(), data)
}

///|
test "generated imgcodecs: imencode rejects unknown extension" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let failed = try {
    let _ = @cv.imencode(".not_a_real_ext", img)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}

///|
test "generated imgcodecs: imwrite to missing directory raises CvError" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let failed = try {
    @cv.imwrite("__no_such_dir__/out.png", img)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}

///|
test "generated imgcodecs: capability queries and imwritemulti" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let path = "_m9_probe_test.png"
  try! @cv.imwrite(path, img)
  assert_eq(try! @cv.have_image_reader(path), true)
  assert_eq(try! @cv.have_image_writer(path), true)
  assert_eq(try! @cv.have_image_reader("x.unknown_ext_xyz"), false)
  let failed = try {
    @cv.imwritemulti("__no_such_dir__/out.tiff", [img])
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}
