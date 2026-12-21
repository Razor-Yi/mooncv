///|
test "mat from_bytes / to_bytes roundtrip" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let m = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  assert_eq(m.rows(), 2)
  assert_eq(m.cols(), 2)
  assert_eq(m.channels(), 3)
  assert_eq(m.is_empty(), false)
  assert_eq(m.typ(), @cv.CV_8UC3)
  assert_eq(m.byte_len(), 12)
  assert_eq(try! m.to_bytes(), data)
}

///|
test "zeros matrix, clone and release" {
  let z = try! @cv.Mat::zeros(4, 3, @cv.CV_8UC1)
  assert_eq(z.rows(), 4)
  assert_eq(z.cols(), 3)
  assert_eq(z.channels(), 1)
  assert_eq(z.byte_len(), 12)
  let c = try! z.clone()
  assert_eq(try! c.to_bytes(), try! z.to_bytes())
  z.release()
  assert_true(z.is_empty())
  assert_eq(c.rows(), 4)
}

///|
test "imwrite then imread roundtrip (png)" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let m = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let path = "_m0_roundtrip_test.png"
  try! @cv.imwrite(path, m)
  let back = try! @cv.imread(path)
  assert_eq(back.rows(), 2)
  assert_eq(back.cols(), 2)
  assert_eq(back.channels(), 3)
  assert_eq(try! back.to_bytes(), data)
}

///|
test "unicode filename roundtrip" {
  let data : Bytes = b"\x10\x20\x30\x40\x50\x60\x70\x80\x90\xa0\xb0\xc0"
  let m = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let path = "_m0_中文路径_test.png"
  try! @cv.imwrite(path, m)
  let back = try! @cv.imread(path)
  assert_eq(back.rows(), 2)
  assert_eq(back.cols(), 2)
  assert_eq(back.channels(), 3)
  assert_eq(try! back.to_bytes(), data)
}

///|
test "repeated imwrite/imread roundtrip" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let m = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let path = "_m0_repeat_test.png"
  for i = 0; i < 20; i = i + 1 {
    try! @cv.imwrite(path, m)
    let back = try! @cv.imread(path)
    assert_eq(back.rows(), 2)
    assert_eq(try! back.to_bytes(), data)
  }
}

///|
test "imread missing file raises CvError" {
  let failed = try {
    let _ = @cv.imread("__mbcv_definitely_missing__.png")
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}

///|
test "from_bytes rejects bad length" {
  let data : Bytes = b"\x01\x02\x03"
  let failed = try {
    let _ = @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}

///|
test "from_bytes rejects invalid type code" {
  let data : Bytes = b"\x01\x02\x03\x04"
  let failed = try {
    let _ = @cv.Mat::from_bytes(1, 1, 1000, data)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(failed)
}
