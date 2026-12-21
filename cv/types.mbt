///|
/// 不透明的 OpenCV Mat 句柄（MoonBit 外部对象，由 C 桥接层创建与回收）。
pub type Mat

///|
/// 一次 C 调用的结果信封（MoonBit 外部对象）。
pub type RawResult

///|
/// 输入 Mat 列表的构建句柄（Array[Mat] -> C++ vector<cv::Mat>）。
pub type MatList

///|
/// 输入 Int 列表的构建句柄（Array[Int] -> C++ vector<int>）。
pub type IntList

///|
/// 输入 Float 列表的构建句柄（Array[Float] -> C++ vector<float>）。
pub type FloatList

///|
/// 矩阵元素类型，对应 OpenCV 的 CV_8UC1 等类型码（语义别名，底层为 Int）。
pub type MatType = Int

///|
/// imread 标志位（语义别名，底层为 Int）。
pub type ImreadFlags = Int

///|
pub(all) struct Size {
  width : Int
  height : Int
}

///|
pub(all) struct Point {
  x : Int
  y : Int
}

///|
pub(all) struct Point2f {
  x : Double
  y : Double
}

///|
pub(all) struct Rect {
  x : Int
  y : Int
  width : Int
  height : Int
}

///|
pub(all) struct Scalar {
  v0 : Double
  v1 : Double
  v2 : Double
  v3 : Double
}

///|
/// OpenCV 调用错误：(code, message, func)。
/// code 为 cv::Error::Code；非 OpenCV 异常为 -1。
///
/// 若本机 MoonBit 已使用新的 `type!` 错误语法，只需把本声明改写为
/// `pub type! CvError { CvError(Int, String, String) }`。
pub suberror CvError {
  CvError(Int, String, String)
}

///|
/// 图像矩（对应 cv::Moments / cv2.moments 的 dict）。
pub(all) struct Moments {
  m00 : Double
  m10 : Double
  m01 : Double
  m20 : Double
  m11 : Double
  m02 : Double
  m30 : Double
  m21 : Double
  m12 : Double
  m03 : Double
  mu20 : Double
  mu11 : Double
  mu02 : Double
  mu30 : Double
  mu21 : Double
  mu12 : Double
  mu03 : Double
  nu20 : Double
  nu11 : Double
  nu02 : Double
  nu30 : Double
  nu21 : Double
  nu12 : Double
  nu03 : Double
}

///|
/// 关键点值类型（对应 cv::KeyPoint / cv2.KeyPoint）。
pub(all) struct KeyPoint {
  x : Double
  y : Double
  size : Double
  angle : Double
  response : Double
  octave : Int
  class_id : Int
}

///|
/// 输入 KeyPoint 列表的构建句柄（Array[KeyPoint] -> C++ vector<cv::KeyPoint>）。
pub type KeyPointList

///|
/// 输入 Point 列表的构建句柄（Array[Point] -> C++ vector<cv::Point>）。
pub type PointList

///|
/// 输入轮廓列表的构建句柄（Array[Array[Point]] -> C++ vector<vector<cv::Point>>）。
pub type ContoursList
