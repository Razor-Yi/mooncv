///|
/// Exports deterministic outputs of the MoonBit binding for tests/parity.py to compare
/// pixel-by-pixel against Python cv2. The script deletes the files afterwards.
test "parity export: write outputs for Python cv2 comparison" {
  let data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c"
  let img = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC3, data)
  let gray = try! @cv.cvt_color(img, @cv.COLOR_BGR2GRAY)
  let (_, binary) = try! @cv.threshold(gray, 5.0, 255.0, @cv.THRESH_BINARY)
  let k3 : @cv.Size = { width: 3, height: 3 }
  let gauss = try! @cv.gaussian_blur(img, k3, 1.0)
  let edges = try! @cv.canny(gray, 10.0, 30.0)
  let kernel = try! @cv.get_structuring_element(@cv.MORPH_RECT, k3)
  let dilated = try! @cv.dilate(img, kernel)
  try! @cv.imwrite("_parity_gray.png", gray)
  try! @cv.imwrite("_parity_threshold.png", binary)
  try! @cv.imwrite("_parity_gaussian.png", gauss)
  try! @cv.imwrite("_parity_canny.png", edges)
  try! @cv.imwrite("_parity_dilate.png", dilated)
}
