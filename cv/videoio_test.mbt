///|
test "generated class: VideoCapture constructors and methods" {
  let cap = try! @cv.VideoCapture::new()
  assert_eq(try! cap.is_opened(), false)
  assert_eq(try! cap.open("__no_such_video__.mp4"), false)
  let (ok, frame) = try! cap.read()
  assert_eq(ok, false)
  assert_true(frame.is_empty())
  try! cap.release()
  let cap2 = try! @cv.VideoCapture::new_from_file("__no_such_video__.mp4")
  assert_eq(try! cap2.is_opened(), false)
}
