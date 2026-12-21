// Hand-written class/factory protocol example: VideoCapture.
// Handle: MoonBit opaque external object `VideoCapture` (finalizer deletes cv::VideoCapture*).

///|
pub fn VideoCapture::new() -> VideoCapture {
  raw_video_capture_new()
}

///|
pub fn VideoCapture::new_from_file(filename : String) -> VideoCapture {
  let cap = VideoCapture::new()
  let _ = try {
    cap.open(filename)
  } catch {
    _ => false
  }
  cap
}

///|
pub fn VideoCapture::open(self : VideoCapture, filename : String) -> Bool raise CvError {
  expect_bool(raw_video_capture_open(self, filename))
}

///|
pub fn VideoCapture::isOpened(self : VideoCapture) -> Bool raise CvError {
  expect_bool(raw_video_capture_is_opened(self))
}

///|
/// 读取下一帧；流结束/未打开时返回 None，真错误 raise CvError。
pub fn VideoCapture::read(self : VideoCapture) -> Mat? raise CvError {
  expect_optional_mat(raw_video_capture_read(self))
}

///|
pub fn VideoCapture::release(self : VideoCapture) -> Unit raise CvError {
  expect_unit(raw_video_capture_release(self))
}
