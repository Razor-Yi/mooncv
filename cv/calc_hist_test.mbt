///|
test "generated imgproc: calc_hist with container inputs" {
  let data : Bytes = b"\x01\x02\x03\x04"
  let mask_data : Bytes = b"\xff\xff\xff\xff"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, data)
  let mask = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, mask_data)
  let images : Array[Mat] = [img]
  let channels : Array[Int] = [0]
  let histSize : Array[Int] = [256]
  let ranges : Array[Float] = [0.0, 256.0]
  let hist = try! @cv.calc_hist(images, channels, mask, histSize, ranges)
  assert_eq(hist.rows(), 1)
  assert_eq(hist.cols(), 256)
  assert_eq(hist.channels(), 1)
  assert_eq(hist.typ(), @cv.CV_32FC1)
  assert_eq(try! hist.to_bytes().length(), 256 * 4)
}
