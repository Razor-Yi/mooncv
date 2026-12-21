# API mapping (auto-generated)

MoonBit identifiers must start with a lowercase letter, so cv2 names starting with
an uppercase letter have their first letter lowercased (`cv2.Canny` -> `@cv.canny`).

| cv2 prototype | MoonBit signature | notes |
|---|---|---|
| `cv2.cvtColor(src, code[, dst[, dstCn[, hint]]]) -> dst` | `@cv.cvtColor(src : Mat, code : Int, dstCn? : Int = 0, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.resize(src, dsize[, dst[, fx[, fy[, interpolation]]]]) -> dst` | `@cv.resize(src : Mat, dsize : Size, fx? : Double = 0.0, fy? : Double = 0.0, interpolation? : Int = INTER_LINEAR) -> Mat` |  |
| `cv2.GaussianBlur(src, ksize, sigmaX[, dst[, sigmaY[, borderType[, hint]]]]) -> dst` | `@cv.gaussianBlur(src : Mat, ksize : Size, sigmaX : Double, sigmaY? : Double = 0.0, borderType? : Int = BORDER_DEFAULT, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.blur(src, ksize[, dst[, anchor[, borderType]]]) -> dst` | `@cv.blur(src : Mat, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor, borderType |
| `cv2.medianBlur(src, ksize[, dst]) -> dst` | `@cv.medianBlur(src : Mat, ksize : Int) -> Mat` |  |
| `cv2.bilateralFilter(src, d, sigmaColor, sigmaSpace[, dst[, borderType]]) -> dst` | `@cv.bilateralFilter(src : Mat, d : Int, sigmaColor : Double, sigmaSpace : Double, borderType? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.threshold(src, thresh, maxval, type[, dst]) -> retval, dst` | `@cv.threshold(src : Mat, thresh : Double, maxval : Double, typ : Int) -> (Double, Mat)` |  |
| `cv2.adaptiveThreshold(src, maxValue, adaptiveMethod, thresholdType, blockSize, C[, dst]) -> dst` | `@cv.adaptiveThreshold(src : Mat, maxValue : Double, adaptiveMethod : Int, thresholdType : Int, blockSize : Int, c : Double) -> Mat` |  |
| `cv2.Canny(image, threshold1, threshold2[, edges[, apertureSize[, L2gradient]]]) -> edges` | `@cv.canny(image : Mat, threshold1 : Double, threshold2 : Double, apertureSize? : Int = 3, l2gradient? : Bool = false) -> Mat` |  |
| `cv2.Sobel(src, ddepth, dx, dy[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.sobel(src : Mat, ddepth : Int, dx : Int, dy : Int, ksize? : Int = 3, scale? : Double = 1.0, delta? : Double = 0.0, borderType? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.Laplacian(src, ddepth[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.laplacian(src : Mat, ddepth : Int, ksize? : Int = 1, scale? : Double = 1.0, delta? : Double = 0.0, borderType? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.dilate(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.dilate(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.erode(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.erode(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.morphologyEx(src, op, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.morphologyEx(src : Mat, op : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.getStructuringElement(shape, ksize[, anchor]) -> retval` | `@cv.getStructuringElement(shape : Int, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor |
| `cv2.equalizeHist(src[, dst]) -> dst` | `@cv.equalizeHist(src : Mat) -> Mat` |  |
| `cv2.warpAffine(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warpAffine(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, borderMode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.warpPerspective(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warpPerspective(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, borderMode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.filter2D(src, ddepth, kernel[, dst[, anchor[, delta[, borderType]]]]) -> dst` | `@cv.filter2D(src : Mat, ddepth : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, delta, borderType |
| `cv2.remap(src, map1, map2, interpolation[, dst[, borderMode[, borderValue[, hint]]]]) -> dst` | `@cv.remap(src : Mat, map1 : Mat, map2 : Mat, interpolation : Int, borderMode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.matchTemplate(image, templ, method[, result[, mask]]) -> result` | `@cv.matchTemplate(image : Mat, templ : Mat, method_ : Int, mask? : Mat) -> Mat` |  |
| `cv2.findContours(image, mode, method[, contours[, hierarchy[, offset]]]) -> contours, hierarchy` | `@cv.findContours(image : Mat, mode : Int, method_ : Int) -> (Array[Mat], Mat)` | omitted optional params (C++ defaults apply): offset |
| `cv2.calcHist(images, channels, mask, histSize, ranges[, hist[, accumulate]]) -> hist` | `@cv.calcHist(images : Array[Mat], channels : Array[Int], mask : Mat, histSize : Array[Int], ranges : Array[Float], accumulate? : Bool = false) -> Mat` |  |
| `cv2.ellipse2Poly(center, axes, angle, arcStart, arcEnd, delta) -> pts` | `@cv.ellipse2Poly(center : Point, axes : Size, angle : Int, arcStart : Int, arcEnd : Int, delta : Int) -> Array[Point]` |  |
| `cv2.getTextSize(text, fontFace, fontScale, thickness) -> retval, baseLine` | `@cv.getTextSize(text : String, fontFace : Int, fontScale : Double, thickness : Int) -> (Size, Int)` |  |
| `cv2.convertScaleAbs(src[, dst[, alpha[, beta]]]) -> dst` | `@cv.convertScaleAbs(src : Mat, alpha? : Double = 1.0, beta? : Double = 0.0) -> Mat` |  |
| `cv2.copyMakeBorder(src, top, bottom, left, right, borderType[, dst[, value]]) -> dst` | `@cv.copyMakeBorder(src : Mat, top : Int, bottom : Int, left : Int, right : Int, borderType : Int) -> Mat` | omitted optional params (C++ defaults apply): value |
| `cv2.split(m[, mv]) -> mv` | `@cv.split(m : Mat) -> Array[Mat]` |  |
| `cv2.minMaxLoc(src[, mask]) -> minVal, maxVal, minLoc, maxLoc` | `@cv.minMaxLoc(src : Mat, mask? : Mat) -> (Double, Double, Point, Point)` |  |
| `cv2.merge(mv[, dst]) -> dst` | `@cv.merge(mv : Array[Mat]) -> Mat` |  |
| `cv2.goodFeaturesToTrack(image, maxCorners, qualityLevel, minDistance[, corners[, mask[, blockSize[, useHarrisDetector[, k]]]]]) -> corners` | `@cv.goodFeaturesToTrack(image : Mat, maxCorners : Int, qualityLevel : Double, minDistance : Double, mask? : Mat, blockSize? : Int = 3, useHarrisDetector? : Bool = false, k? : Double = 0.04) -> Mat` |  |
| `cv2.imread(filename[, flags]) -> retval` | `@cv.imread(filename : String, flags? : Int = IMREAD_COLOR_BGR) -> Mat` |  |
| `cv2.imwrite(filename, img[, params]) -> retval` | `@cv.imwrite(filename : String, img : Mat, params? : Array[Int] = []) -> Unit` |  |
| `cv2.imencode(ext, img[, params]) -> retval, buf` | `@cv.imencode(ext : String, img : Mat, params? : Array[Int] = []) -> Bytes` |  |
| `cv2.imdecode(buf, flags) -> retval` | `@cv.imdecode(buf : Mat, flags : Int) -> Mat` |  |
| `cv2.boundingRect(array) -> retval` | `@cv.boundingRect(array : Mat) -> Rect` |  |
| `cv2.contourArea(contour[, oriented]) -> retval` | `@cv.contourArea(contour : Mat, oriented? : Bool = false) -> Double` |  |
| `cv2.arcLength(curve, closed) -> retval` | `@cv.arcLength(curve : Mat, closed : Bool) -> Double` |  |
| `cv2.getRotationMatrix2D(center, angle, scale) -> retval` | `@cv.getRotationMatrix2D(center : Point2f, angle : Double, scale : Double) -> Mat` |  |
| `cv2.getPerspectiveTransform(src, dst[, solveMethod]) -> retval` | `@cv.getPerspectiveTransform(src : Mat, dst : Mat, solveMethod? : Int = DECOMP_LU) -> Mat` |  |
| `cv2.moments(array[, binaryImage]) -> retval` | `@cv.moments(array : Mat, binaryImage? : Bool = false) -> Moments` |  |
| `cv2.minEnclosingCircle(points) -> center, radius` | `@cv.minEnclosingCircle(points : Mat) -> (Point2f, Double)` |  |
| `cv2.currentUIFramework() -> retval` | `@cv.currentUIFramework() -> String` |  |

## Classes and factories (auto-generated)

| cv2 | MoonBit | notes |
|---|---|---|
| `cv2.createCLAHE([, clipLimit[, tileGridSize]]) -> retval` | `@cv.createCLAHE(clipLimit? : Double = 40.0) -> CLAHE` | class factory |
| `cv2.ORB_create([, nfeatures[, scaleFactor[, nlevels[, edgeThreshold[, firstLevel[, WTA_K[, scoreType[, patchSize[, fastThreshold]]]]]]]]]) -> retval` | `@cv.orb_create(nfeatures? : Int = 500, scaleFactor? : Float = 1.2, nlevels? : Int = 8, edgeThreshold? : Int = 31, firstLevel? : Int = 0, wTA_K? : Int = 2) -> ORB` | class factory |
| `cv2.SIFT_create([, nfeatures[, nOctaveLayers[, contrastThreshold[, edgeThreshold[, sigma[, enable_precise_upscale]]]]]]) -> retval` | `@cv.sift_create(nfeatures? : Int = 0, nOctaveLayers? : Int = 3, contrastThreshold? : Double = 0.04, edgeThreshold? : Double = 10.0, sigma? : Double = 1.6, enable_precise_upscale? : Bool = false) -> SIFT` | class factory |
| `cv2.VideoCapture() -> <VideoCapture object>` | `@cv.VideoCapture::new() -> VideoCapture` | constructor |
| `cv2.VideoCapture(filename[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_file(filename : String, apiPreference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.VideoCapture(index[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_index(index : Int, apiPreference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.apply(src[, dst]) -> dst` | `@cv.CLAHE::apply(self : CLAHE, src : Mat) -> Mat` | |
| `cv2.setClipLimit(clipLimit) -> None` | `@cv.CLAHE::setClipLimit(self : CLAHE, clipLimit : Double) -> Unit` | |
| `cv2.getClipLimit() -> retval` | `@cv.CLAHE::getClipLimit(self : CLAHE) -> Double` | |
| `cv2.setTilesGridSize(tileGridSize) -> None` | `@cv.CLAHE::setTilesGridSize(self : CLAHE, tileGridSize : Size) -> Unit` | |
| `cv2.getTilesGridSize() -> retval` | `@cv.CLAHE::getTilesGridSize(self : CLAHE) -> Size` | |
| `cv2.setBitShift(bitShift) -> None` | `@cv.CLAHE::setBitShift(self : CLAHE, bitShift : Int) -> Unit` | |
| `cv2.getBitShift() -> retval` | `@cv.CLAHE::getBitShift(self : CLAHE) -> Int` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.ORB::detectAndCompute(self : ORB, image : Mat, mask : Mat, useProvidedKeypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.ORB::compute(self : ORB, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.ORB::getDefaultName(self : ORB) -> String` | |
| `cv2.setMaxFeatures(maxFeatures) -> None` | `@cv.ORB::setMaxFeatures(self : ORB, maxFeatures : Int) -> Unit` | |
| `cv2.getMaxFeatures() -> retval` | `@cv.ORB::getMaxFeatures(self : ORB) -> Int` | |
| `cv2.setScaleFactor(scaleFactor) -> None` | `@cv.ORB::setScaleFactor(self : ORB, scaleFactor : Double) -> Unit` | |
| `cv2.getScaleFactor() -> retval` | `@cv.ORB::getScaleFactor(self : ORB) -> Double` | |
| `cv2.setNLevels(nlevels) -> None` | `@cv.ORB::setNLevels(self : ORB, nlevels : Int) -> Unit` | |
| `cv2.getNLevels() -> retval` | `@cv.ORB::getNLevels(self : ORB) -> Int` | |
| `cv2.setEdgeThreshold(edgeThreshold) -> None` | `@cv.ORB::setEdgeThreshold(self : ORB, edgeThreshold : Int) -> Unit` | |
| `cv2.getEdgeThreshold() -> retval` | `@cv.ORB::getEdgeThreshold(self : ORB) -> Int` | |
| `cv2.setFirstLevel(firstLevel) -> None` | `@cv.ORB::setFirstLevel(self : ORB, firstLevel : Int) -> Unit` | |
| `cv2.getFirstLevel() -> retval` | `@cv.ORB::getFirstLevel(self : ORB) -> Int` | |
| `cv2.setWTA_K(wta_k) -> None` | `@cv.ORB::setWTA_K(self : ORB, wta_k : Int) -> Unit` | |
| `cv2.getWTA_K() -> retval` | `@cv.ORB::getWTA_K(self : ORB) -> Int` | |
| `cv2.setPatchSize(patchSize) -> None` | `@cv.ORB::setPatchSize(self : ORB, patchSize : Int) -> Unit` | |
| `cv2.getPatchSize() -> retval` | `@cv.ORB::getPatchSize(self : ORB) -> Int` | |
| `cv2.setFastThreshold(fastThreshold) -> None` | `@cv.ORB::setFastThreshold(self : ORB, fastThreshold : Int) -> Unit` | |
| `cv2.getFastThreshold() -> retval` | `@cv.ORB::getFastThreshold(self : ORB) -> Int` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.SIFT::detectAndCompute(self : SIFT, image : Mat, mask : Mat, useProvidedKeypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.SIFT::compute(self : SIFT, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.SIFT::getDefaultName(self : SIFT) -> String` | |
| `cv2.setNFeatures(maxFeatures) -> None` | `@cv.SIFT::setNFeatures(self : SIFT, maxFeatures : Int) -> Unit` | |
| `cv2.getNFeatures() -> retval` | `@cv.SIFT::getNFeatures(self : SIFT) -> Int` | |
| `cv2.setNOctaveLayers(nOctaveLayers) -> None` | `@cv.SIFT::setNOctaveLayers(self : SIFT, nOctaveLayers : Int) -> Unit` | |
| `cv2.getNOctaveLayers() -> retval` | `@cv.SIFT::getNOctaveLayers(self : SIFT) -> Int` | |
| `cv2.setContrastThreshold(contrastThreshold) -> None` | `@cv.SIFT::setContrastThreshold(self : SIFT, contrastThreshold : Double) -> Unit` | |
| `cv2.getContrastThreshold() -> retval` | `@cv.SIFT::getContrastThreshold(self : SIFT) -> Double` | |
| `cv2.setEdgeThreshold(edgeThreshold) -> None` | `@cv.SIFT::setEdgeThreshold(self : SIFT, edgeThreshold : Double) -> Unit` | |
| `cv2.getEdgeThreshold() -> retval` | `@cv.SIFT::getEdgeThreshold(self : SIFT) -> Double` | |
| `cv2.setSigma(sigma) -> None` | `@cv.SIFT::setSigma(self : SIFT, sigma : Double) -> Unit` | |
| `cv2.getSigma() -> retval` | `@cv.SIFT::getSigma(self : SIFT) -> Double` | |
| `cv2.open(filename[, apiPreference]) -> retval` | `@cv.VideoCapture::open(self : VideoCapture, filename : String, apiPreference? : Int = CAP_ANY) -> Bool` | |
| `cv2.isOpened() -> retval` | `@cv.VideoCapture::isOpened(self : VideoCapture) -> Bool` | |
| `cv2.release() -> None` | `@cv.VideoCapture::release(self : VideoCapture) -> Unit` | |
| `cv2.read([, image]) -> retval, image` | `@cv.VideoCapture::read(self : VideoCapture) -> (Bool, Mat)` | |
| `cv2.grab() -> retval` | `@cv.VideoCapture::grab(self : VideoCapture) -> Bool` | |
| `cv2.get(propId) -> retval` | `@cv.VideoCapture::get(self : VideoCapture, propId : Int) -> Double` | |
| `cv2.set(propId, value) -> retval` | `@cv.VideoCapture::set(self : VideoCapture, propId : Int, value : Double) -> Bool` | |
