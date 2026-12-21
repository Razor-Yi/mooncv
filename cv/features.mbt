// Hand-written class/factory protocol example 2: SIFT (cv::Ptr<cv::SIFT> + KeyPoint container).

///|
/// 对应 cv2.SIFT_create(...)；MoonBit 标识符需小写开头，因此提供为 SIFT::create()。
pub fn SIFT::create(
  nfeatures? : Int = 0,
  nOctaveLayers? : Int = 3,
  contrastThreshold? : Double = 0.04,
  edgeThreshold? : Double = 10.0,
  sigma? : Double = 1.6,
  enable_precise_upscale? : Bool = false,
) -> SIFT {
  raw_sift_create(
    nfeatures,
    nOctaveLayers,
    contrastThreshold,
    edgeThreshold,
    sigma,
    if enable_precise_upscale {
      1
    } else {
      0
    },
  )
}

///|
/// 对应的 cv2 用法：cv2.SIFT_create([...])
pub fn sift_create(
  nfeatures? : Int = 0,
  nOctaveLayers? : Int = 3,
  contrastThreshold? : Double = 0.04,
  edgeThreshold? : Double = 10.0,
  sigma? : Double = 1.6,
  enable_precise_upscale? : Bool = false,
) -> SIFT {
  SIFT::create(
    nfeatures~,
    nOctaveLayers~,
    contrastThreshold~,
    edgeThreshold~,
    sigma~,
    enable_precise_upscale~,
  )
}

///|
/// 对应 cv2 用法：keypoints, descriptors = sift.detectAndCompute(image, mask)
pub fn SIFT::detectAndCompute(
  self : SIFT,
  image : Mat,
  mask? : Mat,
) -> (Array[KeyPoint], Mat) raise CvError {
  let res = match mask {
    Some(m) => raw_sift_detect_and_compute(self, image, m)
    None => raw_sift_detect_and_compute_no_mask(self, image)
  }
  expect_keypoints_mat(res)
}
