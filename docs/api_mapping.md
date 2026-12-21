# API mapping (auto-generated)

MoonBit identifiers must start with a lowercase letter, so cv2 names starting with
an uppercase letter have their first letter lowercased (`cv2.Canny` -> `@cv.canny`).

| cv2 prototype | MoonBit signature | notes |
|---|---|---|
| `cv2.cvtColor(src, code[, dst[, dstCn[, hint]]]) -> dst` | `@cv.cvt_color(src : Mat, code : Int, dst_cn? : Int = 0, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.resize(src, dsize[, dst[, fx[, fy[, interpolation]]]]) -> dst` | `@cv.resize(src : Mat, dsize : Size, fx? : Double = 0.0, fy? : Double = 0.0, interpolation? : Int = INTER_LINEAR) -> Mat` |  |
| `cv2.GaussianBlur(src, ksize, sigmaX[, dst[, sigmaY[, borderType[, hint]]]]) -> dst` | `@cv.gaussian_blur(src : Mat, ksize : Size, sigma_x : Double, sigma_y? : Double = 0.0, border_type? : Int = BORDER_DEFAULT, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.blur(src, ksize[, dst[, anchor[, borderType]]]) -> dst` | `@cv.blur(src : Mat, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor, borderType |
| `cv2.medianBlur(src, ksize[, dst]) -> dst` | `@cv.median_blur(src : Mat, ksize : Int) -> Mat` |  |
| `cv2.bilateralFilter(src, d, sigmaColor, sigmaSpace[, dst[, borderType]]) -> dst` | `@cv.bilateral_filter(src : Mat, d : Int, sigma_color : Double, sigma_space : Double, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.threshold(src, thresh, maxval, type[, dst]) -> retval, dst` | `@cv.threshold(src : Mat, thresh : Double, maxval : Double, typ : Int) -> (Double, Mat)` |  |
| `cv2.adaptiveThreshold(src, maxValue, adaptiveMethod, thresholdType, blockSize, C[, dst]) -> dst` | `@cv.adaptive_threshold(src : Mat, max_value : Double, adaptive_method : Int, threshold_type : Int, block_size : Int, c : Double) -> Mat` |  |
| `cv2.Canny(image, threshold1, threshold2[, edges[, apertureSize[, L2gradient]]]) -> edges` | `@cv.canny(image : Mat, threshold1 : Double, threshold2 : Double, aperture_size? : Int = 3, l2gradient? : Bool = false) -> Mat` |  |
| `cv2.Sobel(src, ddepth, dx, dy[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.sobel(src : Mat, ddepth : Int, dx : Int, dy : Int, ksize? : Int = 3, scale? : Double = 1.0, delta? : Double = 0.0, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.Laplacian(src, ddepth[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.laplacian(src : Mat, ddepth : Int, ksize? : Int = 1, scale? : Double = 1.0, delta? : Double = 0.0, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.dilate(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.dilate(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.erode(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.erode(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.morphologyEx(src, op, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.morphology_ex(src : Mat, op : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.getStructuringElement(shape, ksize[, anchor]) -> retval` | `@cv.get_structuring_element(shape : Int, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor |
| `cv2.equalizeHist(src[, dst]) -> dst` | `@cv.equalize_hist(src : Mat) -> Mat` |  |
| `cv2.warpAffine(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warp_affine(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.warpPerspective(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warp_perspective(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.filter2D(src, ddepth, kernel[, dst[, anchor[, delta[, borderType]]]]) -> dst` | `@cv.filter2_d(src : Mat, ddepth : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, delta, borderType |
| `cv2.remap(src, map1, map2, interpolation[, dst[, borderMode[, borderValue[, hint]]]]) -> dst` | `@cv.remap(src : Mat, map1 : Mat, map2 : Mat, interpolation : Int, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.matchTemplate(image, templ, method[, result[, mask]]) -> result` | `@cv.match_template(image : Mat, templ : Mat, method_ : Int, mask? : Mat) -> Mat` |  |
| `cv2.findContours(image, mode, method[, contours[, hierarchy[, offset]]]) -> contours, hierarchy` | `@cv.find_contours(image : Mat, mode : Int, method_ : Int) -> (Array[Mat], Mat)` | omitted optional params (C++ defaults apply): offset |
| `cv2.calcHist(images, channels, mask, histSize, ranges[, hist[, accumulate]]) -> hist` | `@cv.calc_hist(images : Array[Mat], channels : Array[Int], mask : Mat, hist_size : Array[Int], ranges : Array[Float], accumulate? : Bool = false) -> Mat` |  |
| `cv2.ellipse2Poly(center, axes, angle, arcStart, arcEnd, delta) -> pts` | `@cv.ellipse2_poly(center : Point, axes : Size, angle : Int, arc_start : Int, arc_end : Int, delta : Int) -> Array[Point]` |  |
| `cv2.getTextSize(text, fontFace, fontScale, thickness) -> retval, baseLine` | `@cv.get_text_size(text : String, font_face : Int, font_scale : Double, thickness : Int) -> (Size, Int)` |  |
| `cv2.convertScaleAbs(src[, dst[, alpha[, beta]]]) -> dst` | `@cv.convert_scale_abs(src : Mat, alpha? : Double = 1.0, beta? : Double = 0.0) -> Mat` |  |
| `cv2.copyMakeBorder(src, top, bottom, left, right, borderType[, dst[, value]]) -> dst` | `@cv.copy_make_border(src : Mat, top : Int, bottom : Int, left : Int, right : Int, border_type : Int) -> Mat` | omitted optional params (C++ defaults apply): value |
| `cv2.split(m[, mv]) -> mv` | `@cv.split(m : Mat) -> Array[Mat]` |  |
| `cv2.minMaxLoc(src[, mask]) -> minVal, maxVal, minLoc, maxLoc` | `@cv.min_max_loc(src : Mat, mask? : Mat) -> (Double, Double, Point, Point)` |  |
| `cv2.merge(mv[, dst]) -> dst` | `@cv.merge(mv : Array[Mat]) -> Mat` |  |
| `cv2.goodFeaturesToTrack(image, maxCorners, qualityLevel, minDistance[, corners[, mask[, blockSize[, useHarrisDetector[, k]]]]]) -> corners` | `@cv.good_features_to_track(image : Mat, max_corners : Int, quality_level : Double, min_distance : Double, mask? : Mat, block_size? : Int = 3, use_harris_detector? : Bool = false, k? : Double = 0.04) -> Mat` |  |
| `cv2.imread(filename[, flags]) -> retval` | `@cv.imread(filename : String, flags? : Int = IMREAD_COLOR_BGR) -> Mat` |  |
| `cv2.imwrite(filename, img[, params]) -> retval` | `@cv.imwrite(filename : String, img : Mat, params? : Array[Int] = []) -> Unit` |  |
| `cv2.imencode(ext, img[, params]) -> retval, buf` | `@cv.imencode(ext : String, img : Mat, params? : Array[Int] = []) -> Bytes` |  |
| `cv2.imdecode(buf, flags) -> retval` | `@cv.imdecode(buf : Mat, flags : Int) -> Mat` |  |
| `cv2.boundingRect(array) -> retval` | `@cv.bounding_rect(array : Mat) -> Rect` |  |
| `cv2.contourArea(contour[, oriented]) -> retval` | `@cv.contour_area(contour : Mat, oriented? : Bool = false) -> Double` |  |
| `cv2.arcLength(curve, closed) -> retval` | `@cv.arc_length(curve : Mat, closed : Bool) -> Double` |  |
| `cv2.getRotationMatrix2D(center, angle, scale) -> retval` | `@cv.get_rotation_matrix2_d(center : Point2f, angle : Double, scale : Double) -> Mat` |  |
| `cv2.getPerspectiveTransform(src, dst[, solveMethod]) -> retval` | `@cv.get_perspective_transform(src : Mat, dst : Mat, solve_method? : Int = DECOMP_LU) -> Mat` |  |
| `cv2.moments(array[, binaryImage]) -> retval` | `@cv.moments(array : Mat, binary_image? : Bool = false) -> Moments` |  |
| `cv2.minEnclosingCircle(points) -> center, radius` | `@cv.min_enclosing_circle(points : Mat) -> (Point2f, Double)` |  |
| `cv2.currentUIFramework() -> retval` | `@cv.current_ui_framework() -> String` |  |

## Classes and factories (auto-generated)

| cv2 | MoonBit | notes |
|---|---|---|
| `cv2.createCLAHE([, clipLimit[, tileGridSize]]) -> retval` | `@cv.create_clahe(clip_limit? : Double = 40.0) -> CLAHE` | class factory |
| `cv2.ORB_create([, nfeatures[, scaleFactor[, nlevels[, edgeThreshold[, firstLevel[, WTA_K[, scoreType[, patchSize[, fastThreshold]]]]]]]]]) -> retval` | `@cv.orb_create(nfeatures? : Int = 500, scale_factor? : Float = 1.2, nlevels? : Int = 8, edge_threshold? : Int = 31, first_level? : Int = 0, wta_k? : Int = 2) -> ORB` | class factory |
| `cv2.SIFT_create([, nfeatures[, nOctaveLayers[, contrastThreshold[, edgeThreshold[, sigma[, enable_precise_upscale]]]]]]) -> retval` | `@cv.sift_create(nfeatures? : Int = 0, n_octave_layers? : Int = 3, contrast_threshold? : Double = 0.04, edge_threshold? : Double = 10.0, sigma? : Double = 1.6, enable_precise_upscale? : Bool = false) -> SIFT` | class factory |
| `cv2.VideoCapture() -> <VideoCapture object>` | `@cv.VideoCapture::new() -> VideoCapture` | constructor |
| `cv2.VideoCapture(filename[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_file(filename : String, api_preference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.VideoCapture(index[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_index(index : Int, api_preference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.apply(src[, dst]) -> dst` | `@cv.CLAHE::apply(self : CLAHE, src : Mat) -> Mat` | |
| `cv2.setClipLimit(clipLimit) -> None` | `@cv.CLAHE::set_clip_limit(self : CLAHE, clip_limit : Double) -> Unit` | |
| `cv2.getClipLimit() -> retval` | `@cv.CLAHE::get_clip_limit(self : CLAHE) -> Double` | |
| `cv2.setTilesGridSize(tileGridSize) -> None` | `@cv.CLAHE::set_tiles_grid_size(self : CLAHE, tile_grid_size : Size) -> Unit` | |
| `cv2.getTilesGridSize() -> retval` | `@cv.CLAHE::get_tiles_grid_size(self : CLAHE) -> Size` | |
| `cv2.setBitShift(bitShift) -> None` | `@cv.CLAHE::set_bit_shift(self : CLAHE, bit_shift : Int) -> Unit` | |
| `cv2.getBitShift() -> retval` | `@cv.CLAHE::get_bit_shift(self : CLAHE) -> Int` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.ORB::detect_and_compute(self : ORB, image : Mat, mask : Mat, use_provided_keypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.ORB::compute(self : ORB, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.ORB::get_default_name(self : ORB) -> String` | |
| `cv2.setMaxFeatures(maxFeatures) -> None` | `@cv.ORB::set_max_features(self : ORB, max_features : Int) -> Unit` | |
| `cv2.getMaxFeatures() -> retval` | `@cv.ORB::get_max_features(self : ORB) -> Int` | |
| `cv2.setScaleFactor(scaleFactor) -> None` | `@cv.ORB::set_scale_factor(self : ORB, scale_factor : Double) -> Unit` | |
| `cv2.getScaleFactor() -> retval` | `@cv.ORB::get_scale_factor(self : ORB) -> Double` | |
| `cv2.setNLevels(nlevels) -> None` | `@cv.ORB::set_n_levels(self : ORB, nlevels : Int) -> Unit` | |
| `cv2.getNLevels() -> retval` | `@cv.ORB::get_n_levels(self : ORB) -> Int` | |
| `cv2.setEdgeThreshold(edgeThreshold) -> None` | `@cv.ORB::set_edge_threshold(self : ORB, edge_threshold : Int) -> Unit` | |
| `cv2.getEdgeThreshold() -> retval` | `@cv.ORB::get_edge_threshold(self : ORB) -> Int` | |
| `cv2.setFirstLevel(firstLevel) -> None` | `@cv.ORB::set_first_level(self : ORB, first_level : Int) -> Unit` | |
| `cv2.getFirstLevel() -> retval` | `@cv.ORB::get_first_level(self : ORB) -> Int` | |
| `cv2.setWTA_K(wta_k) -> None` | `@cv.ORB::set_wta_k(self : ORB, wta_k : Int) -> Unit` | |
| `cv2.getWTA_K() -> retval` | `@cv.ORB::get_wta_k(self : ORB) -> Int` | |
| `cv2.setPatchSize(patchSize) -> None` | `@cv.ORB::set_patch_size(self : ORB, patch_size : Int) -> Unit` | |
| `cv2.getPatchSize() -> retval` | `@cv.ORB::get_patch_size(self : ORB) -> Int` | |
| `cv2.setFastThreshold(fastThreshold) -> None` | `@cv.ORB::set_fast_threshold(self : ORB, fast_threshold : Int) -> Unit` | |
| `cv2.getFastThreshold() -> retval` | `@cv.ORB::get_fast_threshold(self : ORB) -> Int` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.SIFT::detect_and_compute(self : SIFT, image : Mat, mask : Mat, use_provided_keypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.SIFT::compute(self : SIFT, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.SIFT::get_default_name(self : SIFT) -> String` | |
| `cv2.setNFeatures(maxFeatures) -> None` | `@cv.SIFT::set_n_features(self : SIFT, max_features : Int) -> Unit` | |
| `cv2.getNFeatures() -> retval` | `@cv.SIFT::get_n_features(self : SIFT) -> Int` | |
| `cv2.setNOctaveLayers(nOctaveLayers) -> None` | `@cv.SIFT::set_n_octave_layers(self : SIFT, n_octave_layers : Int) -> Unit` | |
| `cv2.getNOctaveLayers() -> retval` | `@cv.SIFT::get_n_octave_layers(self : SIFT) -> Int` | |
| `cv2.setContrastThreshold(contrastThreshold) -> None` | `@cv.SIFT::set_contrast_threshold(self : SIFT, contrast_threshold : Double) -> Unit` | |
| `cv2.getContrastThreshold() -> retval` | `@cv.SIFT::get_contrast_threshold(self : SIFT) -> Double` | |
| `cv2.setEdgeThreshold(edgeThreshold) -> None` | `@cv.SIFT::set_edge_threshold(self : SIFT, edge_threshold : Double) -> Unit` | |
| `cv2.getEdgeThreshold() -> retval` | `@cv.SIFT::get_edge_threshold(self : SIFT) -> Double` | |
| `cv2.setSigma(sigma) -> None` | `@cv.SIFT::set_sigma(self : SIFT, sigma : Double) -> Unit` | |
| `cv2.getSigma() -> retval` | `@cv.SIFT::get_sigma(self : SIFT) -> Double` | |
| `cv2.open(filename[, apiPreference]) -> retval` | `@cv.VideoCapture::open(self : VideoCapture, filename : String, api_preference? : Int = CAP_ANY) -> Bool` | |
| `cv2.isOpened() -> retval` | `@cv.VideoCapture::is_opened(self : VideoCapture) -> Bool` | |
| `cv2.release() -> None` | `@cv.VideoCapture::release(self : VideoCapture) -> Unit` | |
| `cv2.read([, image]) -> retval, image` | `@cv.VideoCapture::read(self : VideoCapture) -> (Bool, Mat)` | |
| `cv2.grab() -> retval` | `@cv.VideoCapture::grab(self : VideoCapture) -> Bool` | |
| `cv2.get(propId) -> retval` | `@cv.VideoCapture::get(self : VideoCapture, prop_id : Int) -> Double` | |
| `cv2.set(propId, value) -> retval` | `@cv.VideoCapture::set(self : VideoCapture, prop_id : Int, value : Double) -> Bool` | |
