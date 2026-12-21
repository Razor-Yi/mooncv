///|
test "class protocol: VideoCapture handle, methods and EOF" {
  let cap = @cv.VideoCapture::new()
  assert_eq(try! cap.isOpened(), false)
  assert_eq(try! cap.open("__no_such_video__.mp4"), false)
  let frame = try! cap.read()
  assert_true(frame is None)
  try! cap.release()
  let cap2 = @cv.VideoCapture::new_from_file("__no_such_video__.mp4")
  assert_eq(try! cap2.isOpened(), false)
}
