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
| `cv2.matchTemplate(image, templ, method[, result[, mask]]) -> result` | `@cv.matchTemplate(image : Mat, templ : Mat, method_ : Int) -> Mat` | omitted optional params (C++ defaults apply): mask |
| `cv2.findContours(image, mode, method[, contours[, hierarchy[, offset]]]) -> contours, hierarchy` | `@cv.findContours(image : Mat, mode : Int, method_ : Int) -> (Array[Mat], Mat)` | omitted optional params (C++ defaults apply): offset |
| `cv2.calcHist(images, channels, mask, histSize, ranges[, hist[, accumulate]]) -> hist` | `@cv.calcHist(images : Array[Mat], channels : Array[Int], mask : Mat, histSize : Array[Int], ranges : Array[Float], accumulate? : Bool = false) -> Mat` |  |
| `cv2.convertScaleAbs(src[, dst[, alpha[, beta]]]) -> dst` | `@cv.convertScaleAbs(src : Mat, alpha? : Double = 1.0, beta? : Double = 0.0) -> Mat` |  |
| `cv2.copyMakeBorder(src, top, bottom, left, right, borderType[, dst[, value]]) -> dst` | `@cv.copyMakeBorder(src : Mat, top : Int, bottom : Int, left : Int, right : Int, borderType : Int) -> Mat` | omitted optional params (C++ defaults apply): value |
| `cv2.split(m[, mv]) -> mv` | `@cv.split(m : Mat) -> Array[Mat]` |  |
| `cv2.minMaxLoc(src[, mask]) -> minVal, maxVal, minLoc, maxLoc` | `@cv.minMaxLoc(src : Mat) -> (Double, Double, Point, Point)` | omitted optional params (C++ defaults apply): mask |
| `cv2.merge(mv[, dst]) -> dst` | `@cv.merge(mv : Array[Mat]) -> Mat` |  |
| `cv2.goodFeaturesToTrack(image, maxCorners, qualityLevel, minDistance[, corners[, mask[, blockSize[, useHarrisDetector[, k]]]]]) -> corners` | `@cv.goodFeaturesToTrack(image : Mat, maxCorners : Int, qualityLevel : Double, minDistance : Double) -> Mat` | omitted optional params (C++ defaults apply): mask, blockSize, useHarrisDetector, k |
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
