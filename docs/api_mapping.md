# API mapping (auto-generated)

MoonBit identifiers must start with a lowercase letter, so cv2 names starting with
an uppercase letter have their first letter lowercased (`cv2.Canny` -> `@cv.canny`).

| cv2 prototype | MoonBit signature | notes |
|---|---|---|
| `cv2.cvtColor(src, code[, dst[, dstCn[, hint]]]) -> dst` | `@cv.cvt_color(src : Mat, code : Int, dst_cn? : Int = 0, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.resize(src, dsize[, dst[, fx[, fy[, interpolation]]]]) -> dst` | `@cv.resize(src : Mat, dsize : Size, fx? : Double = 0.0, fy? : Double = 0.0, interpolation? : Int = INTER_LINEAR) -> Mat` |  |
| `cv2.GaussianBlur(src, ksize, sigmaX[, dst[, sigmaY[, borderType[, hint]]]]) -> dst` | `@cv.gaussian_blur(src : Mat, ksize : Size, sigma_x : Double, sigma_y? : Double = 0.0, border_type? : Int = BORDER_DEFAULT, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.blur(src, ksize[, dst[, anchor[, borderType]]]) -> dst` | `@cv.blur(src : Mat, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor, borderType |
| `cv2.boxFilter(src, ddepth, ksize[, dst[, anchor[, normalize[, borderType]]]]) -> dst` | `@cv.box_filter(src : Mat, ddepth : Int, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor, normalize, borderType |
| `cv2.sqrBoxFilter(src, ddepth, ksize[, dst[, anchor[, normalize[, borderType]]]]) -> dst` | `@cv.sqr_box_filter(src : Mat, ddepth : Int, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor, normalize, borderType |
| `cv2.sepFilter2D(src, ddepth, kernelX, kernelY[, dst[, anchor[, delta[, borderType]]]]) -> dst` | `@cv.sep_filter2_d(src : Mat, ddepth : Int, kernel_x : Mat, kernel_y : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, delta, borderType |
| `cv2.medianBlur(src, ksize[, dst]) -> dst` | `@cv.median_blur(src : Mat, ksize : Int) -> Mat` |  |
| `cv2.bilateralFilter(src, d, sigmaColor, sigmaSpace[, dst[, borderType]]) -> dst` | `@cv.bilateral_filter(src : Mat, d : Int, sigma_color : Double, sigma_space : Double, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.stackBlur(src, ksize[, dst]) -> dst` | `@cv.stack_blur(src : Mat, ksize : Size) -> Mat` |  |
| `cv2.threshold(src, thresh, maxval, type[, dst]) -> retval, dst` | `@cv.threshold(src : Mat, thresh : Double, maxval : Double, typ : Int) -> (Double, Mat)` |  |
| `cv2.adaptiveThreshold(src, maxValue, adaptiveMethod, thresholdType, blockSize, C[, dst]) -> dst` | `@cv.adaptive_threshold(src : Mat, max_value : Double, adaptive_method : Int, threshold_type : Int, block_size : Int, c : Double) -> Mat` |  |
| `cv2.Canny(image, threshold1, threshold2[, edges[, apertureSize[, L2gradient]]]) -> edges` | `@cv.canny(image : Mat, threshold1 : Double, threshold2 : Double, aperture_size? : Int = 3, l2gradient? : Bool = false) -> Mat` |  |
| `cv2.Sobel(src, ddepth, dx, dy[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.sobel(src : Mat, ddepth : Int, dx : Int, dy : Int, ksize? : Int = 3, scale? : Double = 1.0, delta? : Double = 0.0, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.Scharr(src, ddepth, dx, dy[, dst[, scale[, delta[, borderType]]]]) -> dst` | `@cv.scharr(src : Mat, ddepth : Int, dx : Int, dy : Int, scale? : Double = 1.0, delta? : Double = 0.0, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.Laplacian(src, ddepth[, dst[, ksize[, scale[, delta[, borderType]]]]]) -> dst` | `@cv.laplacian(src : Mat, ddepth : Int, ksize? : Int = 1, scale? : Double = 1.0, delta? : Double = 0.0, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.dilate(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.dilate(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.erode(src, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.erode(src : Mat, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.morphologyEx(src, op, kernel[, dst[, anchor[, iterations[, borderType[, borderValue]]]]]) -> dst` | `@cv.morphology_ex(src : Mat, op : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, iterations, borderType, borderValue |
| `cv2.getStructuringElement(shape, ksize[, anchor]) -> retval` | `@cv.get_structuring_element(shape : Int, ksize : Size) -> Mat` | omitted optional params (C++ defaults apply): anchor |
| `cv2.getGaussianKernel(ksize, sigma[, ktype]) -> retval` | `@cv.get_gaussian_kernel(ksize : Int, sigma : Double, ktype? : Int = CV_64F) -> Mat` |  |
| `cv2.getGaborKernel(ksize, sigma, theta, lambd, gamma[, psi[, ktype]]) -> retval` | `@cv.get_gabor_kernel(ksize : Size, sigma : Double, theta : Double, lambd : Double, gamma : Double) -> Mat` | omitted optional params (C++ defaults apply): psi, ktype |
| `cv2.equalizeHist(src[, dst]) -> dst` | `@cv.equalize_hist(src : Mat) -> Mat` |  |
| `cv2.warpAffine(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warp_affine(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.warpPerspective(src, M, dsize[, dst[, flags[, borderMode[, borderValue[, hint]]]]]) -> dst` | `@cv.warp_perspective(src : Mat, m : Mat, dsize : Size, flags? : Int = INTER_LINEAR, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.warpPolar(src, dsize, center, maxRadius, flags[, dst]) -> dst` | `@cv.warp_polar(src : Mat, dsize : Size, center : Point2f, max_radius : Double, flags : Int) -> Mat` |  |
| `cv2.getRectSubPix(image, patchSize, center[, patch[, patchType]]) -> patch` | `@cv.get_rect_sub_pix(image : Mat, patch_size : Size, center : Point2f, patch_type? : Int = -1) -> Mat` |  |
| `cv2.filter2D(src, ddepth, kernel[, dst[, anchor[, delta[, borderType]]]]) -> dst` | `@cv.filter2_d(src : Mat, ddepth : Int, kernel : Mat) -> Mat` | omitted optional params (C++ defaults apply): anchor, delta, borderType |
| `cv2.remap(src, map1, map2, interpolation[, dst[, borderMode[, borderValue[, hint]]]]) -> dst` | `@cv.remap(src : Mat, map1 : Mat, map2 : Mat, interpolation : Int, border_mode? : Int = BORDER_CONSTANT) -> Mat` | omitted optional params (C++ defaults apply): borderValue, hint |
| `cv2.matchTemplate(image, templ, method[, result[, mask]]) -> result` | `@cv.match_template(image : Mat, templ : Mat, method_ : Int, mask? : Mat) -> Mat` |  |
| `cv2.findContours(image, mode, method[, contours[, hierarchy[, offset]]]) -> contours, hierarchy` | `@cv.find_contours(image : Mat, mode : Int, method_ : Int) -> (Array[Mat], Mat)` | omitted optional params (C++ defaults apply): offset |
| `cv2.findContoursLinkRuns(image[, contours[, hierarchy]]) -> contours, hierarchy` | `@cv.find_contours_link_runs(image : Mat) -> (Array[Mat], Mat)` |  |
| `cv2.connectedComponents(image[, labels[, connectivity[, ltype]]]) -> retval, labels` | `@cv.connected_components(image : Mat, connectivity? : Int = 8, ltype? : Int = CV_32S) -> (Int, Mat)` |  |
| `cv2.distanceTransform(src, distanceType, maskSize[, dst[, dstType]]) -> dst` | `@cv.distance_transform(src : Mat, distance_type : Int, mask_size : Int, dst_type? : Int = CV_32F) -> Mat` |  |
| `cv2.integral(src[, sum[, sdepth]]) -> sum` | `@cv.integral(src : Mat, sdepth? : Int = -1) -> Mat` |  |
| `cv2.pyrDown(src[, dst[, dstsize[, borderType]]]) -> dst` | `@cv.pyr_down(src : Mat) -> Mat` | omitted optional params (C++ defaults apply): dstsize, borderType |
| `cv2.pyrUp(src[, dst[, dstsize[, borderType]]]) -> dst` | `@cv.pyr_up(src : Mat) -> Mat` | omitted optional params (C++ defaults apply): dstsize, borderType |
| `cv2.calcHist(images, channels, mask, histSize, ranges[, hist[, accumulate]]) -> hist` | `@cv.calc_hist(images : Array[Mat], channels : Array[Int], mask : Mat, hist_size : Array[Int], ranges : Array[Float], accumulate? : Bool = false) -> Mat` |  |
| `cv2.calcBackProject(images, channels, hist, ranges, scale[, dst]) -> dst` | `@cv.calc_back_project(images : Array[Mat], channels : Array[Int], hist : Mat, ranges : Array[Float], scale : Double) -> Mat` |  |
| `cv2.compareHist(H1, H2, method) -> retval` | `@cv.compare_hist(h1 : Mat, h2 : Mat, method_ : Int) -> Double` |  |
| `cv2.ellipse2Poly(center, axes, angle, arcStart, arcEnd, delta) -> pts` | `@cv.ellipse2_poly(center : Point, axes : Size, angle : Int, arc_start : Int, arc_end : Int, delta : Int) -> Array[Point]` |  |
| `cv2.getTextSize(text, fontFace, fontScale, thickness) -> retval, baseLine` | `@cv.get_text_size(text : String, font_face : Int, font_scale : Double, thickness : Int) -> (Size, Int)` |  |
| `cv2.getFontScaleFromHeight(fontFace, pixelHeight[, thickness]) -> retval` | `@cv.get_font_scale_from_height(font_face : Int, pixel_height : Int, thickness? : Int = 1) -> Double` |  |
| `cv2.createHanningWindow(winSize, type[, dst]) -> dst` | `@cv.create_hanning_window(win_size : Size, typ : Int) -> Mat` |  |
| `cv2.applyColorMap(src, colormap[, dst]) -> dst` | `@cv.apply_color_map(src : Mat, colormap : Int) -> Mat` |  |
| `cv2.blendLinear(src1, src2, weights1, weights2[, dst]) -> dst` | `@cv.blend_linear(src1 : Mat, src2 : Mat, weights1 : Mat, weights2 : Mat) -> Mat` |  |
| `cv2.alphaComposite(overlay, background[, dst[, op[, premultiplied]]]) -> dst` | `@cv.alpha_composite(overlay : Mat, background : Mat, op? : Int = ALPHA_COMPOSITE_OVER, premultiplied? : Bool = false) -> Mat` |  |
| `cv2.demosaicing(src, code[, dst[, dstCn]]) -> dst` | `@cv.demosaicing(src : Mat, code : Int, dst_cn? : Int = 0) -> Mat` |  |
| `cv2.cvtColorTwoPlane(src1, src2, code[, dst[, hint]]) -> dst` | `@cv.cvt_color_two_plane(src1 : Mat, src2 : Mat, code : Int, hint? : Int = ALGO_HINT_DEFAULT) -> Mat` |  |
| `cv2.cornerHarris(src, blockSize, ksize, k[, dst[, borderType]]) -> dst` | `@cv.corner_harris(src : Mat, block_size : Int, ksize : Int, k : Double, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.cornerMinEigenVal(src, blockSize[, dst[, ksize[, borderType]]]) -> dst` | `@cv.corner_min_eigen_val(src : Mat, block_size : Int, ksize? : Int = 3, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.cornerEigenValsAndVecs(src, blockSize, ksize[, dst[, borderType]]) -> dst` | `@cv.corner_eigen_vals_and_vecs(src : Mat, block_size : Int, ksize : Int, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.preCornerDetect(src, ksize[, dst[, borderType]]) -> dst` | `@cv.pre_corner_detect(src : Mat, ksize : Int, border_type? : Int = BORDER_DEFAULT) -> Mat` |  |
| `cv2.HoughLines(image, rho, theta, threshold[, lines[, srn[, stn[, min_theta[, max_theta[, use_edgeval]]]]]]) -> lines` | `@cv.hough_lines(image : Mat, rho : Double, theta : Double, threshold : Int, srn? : Double = 0.0, stn? : Double = 0.0, min_theta? : Double = 0.0) -> Mat` | omitted optional params (C++ defaults apply): max_theta, use_edgeval |
| `cv2.HoughLinesP(image, rho, theta, threshold[, lines[, minLineLength[, maxLineGap]]]) -> lines` | `@cv.hough_lines_p(image : Mat, rho : Double, theta : Double, threshold : Int, min_line_length? : Double = 0.0, max_line_gap? : Double = 0.0) -> Mat` |  |
| `cv2.HoughCircles(image, method, dp, minDist[, circles[, param1[, param2[, minRadius[, maxRadius]]]]]) -> circles` | `@cv.hough_circles(image : Mat, method_ : Int, dp : Double, min_dist : Double, param1? : Double = 100.0, param2? : Double = 100.0, min_radius? : Int = 0, max_radius? : Int = 0) -> Mat` |  |
| `cv2.HoughLinesPointSet(point, lines_max, threshold, min_rho, max_rho, rho_step, min_theta, max_theta, theta_step[, lines]) -> lines` | `@cv.hough_lines_point_set(point : Mat, lines_max : Int, threshold : Int, min_rho : Double, max_rho : Double, rho_step : Double, min_theta : Double, max_theta : Double, theta_step : Double) -> Mat` |  |
| `cv2.pyrMeanShiftFiltering(src, sp, sr[, dst[, maxLevel[, termcrit]]]) -> dst` | `@cv.pyr_mean_shift_filtering(src : Mat, sp : Double, sr : Double, max_level? : Int = 1) -> Mat` | omitted optional params (C++ defaults apply): termcrit |
| `cv2.undistort(src, cameraMatrix, distCoeffs[, dst[, newCameraMatrix]]) -> dst` | `@cv.undistort(src : Mat, camera_matrix : Mat, dist_coeffs : Mat, new_camera_matrix? : Mat) -> Mat` |  |
| `cv2.circle(img, center, radius, color[, thickness[, lineType[, shift]]]) -> img` | `@cv.circle(img_in : Mat, center : Point, radius : Int, color : Scalar, thickness? : Int = 1, line_type? : Int = LINE_8, shift? : Int = 0) -> Mat` |  |
| `cv2.rectangle(img, pt1, pt2, color[, thickness[, lineType[, shift]]]) -> img` | `@cv.rectangle(img_in : Mat, pt1 : Point, pt2 : Point, color : Scalar, thickness? : Int = 1, line_type? : Int = LINE_8, shift? : Int = 0) -> Mat` |  |
| `cv2.line(img, pt1, pt2, color[, thickness[, lineType[, shift]]]) -> img` | `@cv.line(img_in : Mat, pt1 : Point, pt2 : Point, color : Scalar, thickness? : Int = 1, line_type? : Int = LINE_8, shift? : Int = 0) -> Mat` |  |
| `cv2.putText(img, text, org, fontFace, fontScale, color[, thickness[, lineType[, bottomLeftOrigin]]]) -> img` | `@cv.put_text(img_in : Mat, text : String, org : Point, font_face : Int, font_scale : Double, color : Scalar, thickness? : Int = 1, line_type? : Int = LINE_8, bottom_left_origin? : Bool = false) -> Mat` |  |
| `cv2.drawMarker(img, position, color[, markerType[, markerSize[, thickness[, line_type]]]]) -> img` | `@cv.draw_marker(img_in : Mat, position : Point, color : Scalar, marker_type? : Int = MARKER_CROSS, marker_size? : Int = 20, thickness? : Int = 1, line_type? : Int = 8) -> Mat` |  |
| `cv2.ellipse(img, center, axes, angle, startAngle, endAngle, color[, thickness[, lineType[, shift]]]) -> img` | `@cv.ellipse(img_in : Mat, center : Point, axes : Size, angle : Double, start_angle : Double, end_angle : Double, color : Scalar, thickness? : Int = 1, line_type? : Int = LINE_8, shift? : Int = 0) -> Mat` |  |
| `cv2.absdiff(src1, src2[, dst]) -> dst` | `@cv.absdiff(src1 : Mat, src2 : Mat) -> Mat` |  |
| `cv2.add(src1, src2[, dst[, mask[, dtype]]]) -> dst` | `@cv.add(src1 : Mat, src2 : Mat, mask? : Mat, dtype? : Int = -1) -> Mat` |  |
| `cv2.addWeighted(src1, alpha, src2, beta, gamma[, dst[, dtype]]) -> dst` | `@cv.add_weighted(src1 : Mat, alpha : Double, src2 : Mat, beta : Double, gamma : Double, dtype? : Int = -1) -> Mat` |  |
| `cv2.bitwise_and(src1, src2[, dst[, mask]]) -> dst` | `@cv.bitwise_and(src1 : Mat, src2 : Mat, mask? : Mat) -> Mat` |  |
| `cv2.bitwise_not(src[, dst[, mask]]) -> dst` | `@cv.bitwise_not(src : Mat, mask? : Mat) -> Mat` |  |
| `cv2.bitwise_or(src1, src2[, dst[, mask]]) -> dst` | `@cv.bitwise_or(src1 : Mat, src2 : Mat, mask? : Mat) -> Mat` |  |
| `cv2.bitwise_xor(src1, src2[, dst[, mask]]) -> dst` | `@cv.bitwise_xor(src1 : Mat, src2 : Mat, mask? : Mat) -> Mat` |  |
| `cv2.borderInterpolate(p, len, borderType) -> retval` | `@cv.border_interpolate(p : Int, len : Int, border_type : Int) -> Int` |  |
| `cv2.compare(src1, src2, cmpop[, dst]) -> dst` | `@cv.compare(src1 : Mat, src2 : Mat, cmpop : Int) -> Mat` |  |
| `cv2.concat(src, axis[, dst]) -> dst` | `@cv.concat(src : Array[Mat], axis : Int) -> Mat` |  |
| `cv2.convertScaleAbs(src[, dst[, alpha[, beta]]]) -> dst` | `@cv.convert_scale_abs(src : Mat, alpha? : Double = 1.0, beta? : Double = 0.0) -> Mat` |  |
| `cv2.copyMakeBorder(src, top, bottom, left, right, borderType[, dst[, value]]) -> dst` | `@cv.copy_make_border(src : Mat, top : Int, bottom : Int, left : Int, right : Int, border_type : Int) -> Mat` | omitted optional params (C++ defaults apply): value |
| `cv2.copyTo(src, mask[, dst]) -> dst` | `@cv.copy_to(src : Mat, mask : Mat) -> Mat` |  |
| `cv2.countNonZero(src) -> retval` | `@cv.count_non_zero(src : Mat) -> Int` |  |
| `cv2.dct(src[, dst[, flags]]) -> dst` | `@cv.dct(src : Mat, flags? : Int = 0) -> Mat` |  |
| `cv2.determinant(mtx) -> retval` | `@cv.determinant(mtx : Mat) -> Double` |  |
| `cv2.dft(src[, dst[, flags[, nonzeroRows]]]) -> dst` | `@cv.dft(src : Mat, flags? : Int = 0, nonzero_rows? : Int = 0) -> Mat` |  |
| `cv2.divSpectrums(a, b, flags[, c[, conjB]]) -> c` | `@cv.div_spectrums(a : Mat, b : Mat, flags : Int, conj_b? : Bool = false) -> Mat` |  |
| `cv2.divide(src1, src2[, dst[, scale[, dtype]]]) -> dst` | `@cv.divide(src1 : Mat, src2 : Mat, scale? : Double = 1.0, dtype? : Int = -1) -> Mat` |  |
| `cv2.exp(src[, dst]) -> dst` | `@cv.exp(src : Mat) -> Mat` |  |
| `cv2.extractChannel(src, coi[, dst]) -> dst` | `@cv.extract_channel(src : Mat, coi : Int) -> Mat` |  |
| `cv2.findNonZero(src[, idx]) -> idx` | `@cv.find_non_zero(src : Mat) -> Mat` |  |
| `cv2.flip(src, flipCode[, dst]) -> dst` | `@cv.flip(src : Mat, flip_code : Int) -> Mat` |  |
| `cv2.gemm(src1, src2, alpha, src3, beta[, dst[, flags]]) -> dst` | `@cv.gemm(src1 : Mat, src2 : Mat, alpha : Double, src3 : Mat, beta : Double, flags? : Int = 0) -> Mat` |  |
| `cv2.getOptimalDFTSize(vecsize) -> retval` | `@cv.get_optimal_dft_size(vecsize : Int) -> Int` |  |
| `cv2.hconcat(src[, dst]) -> dst` | `@cv.hconcat(src : Array[Mat]) -> Mat` |  |
| `cv2.idct(src[, dst[, flags]]) -> dst` | `@cv.idct(src : Mat, flags? : Int = 0) -> Mat` |  |
| `cv2.idft(src[, dst[, flags[, nonzeroRows]]]) -> dst` | `@cv.idft(src : Mat, flags? : Int = 0, nonzero_rows? : Int = 0) -> Mat` |  |
| `cv2.inRange(src, lowerb, upperb[, dst]) -> dst` | `@cv.in_range(src : Mat, lowerb : Mat, upperb : Mat) -> Mat` |  |
| `cv2.invert(src[, dst[, flags]]) -> retval, dst` | `@cv.invert(src : Mat, flags? : Int = DECOMP_LU) -> (Double, Mat)` |  |
| `cv2.log(src[, dst]) -> dst` | `@cv.log(src : Mat) -> Mat` |  |
| `cv2.LUT(src, lut[, dst]) -> dst` | `@cv.lut(src : Mat, lut : Mat) -> Mat` |  |
| `cv2.Mahalanobis(v1, v2, icovar) -> retval` | `@cv.mahalanobis(v1 : Mat, v2 : Mat, icovar : Mat) -> Double` |  |
| `cv2.magnitude(x, y[, magnitude]) -> magnitude` | `@cv.magnitude(x : Mat, y : Mat) -> Mat` |  |
| `cv2.max(src1, src2[, dst]) -> dst` | `@cv.max(src1 : Mat, src2 : Mat) -> Mat` |  |
| `cv2.merge(mv[, dst]) -> dst` | `@cv.merge(mv : Array[Mat]) -> Mat` |  |
| `cv2.min(src1, src2[, dst]) -> dst` | `@cv.min(src1 : Mat, src2 : Mat) -> Mat` |  |
| `cv2.minMaxLoc(src[, mask]) -> minVal, maxVal, minLoc, maxLoc` | `@cv.min_max_loc(src : Mat, mask? : Mat) -> (Double, Double, Point, Point)` |  |
| `cv2.mulSpectrums(a, b, flags[, c[, conjB]]) -> c` | `@cv.mul_spectrums(a : Mat, b : Mat, flags : Int, conj_b? : Bool = false) -> Mat` |  |
| `cv2.mulTransposed(src, aTa[, dst[, delta[, scale[, dtype]]]]) -> dst` | `@cv.mul_transposed(src : Mat, a_ta : Bool, delta? : Mat, scale? : Double = 1.0, dtype? : Int = -1) -> Mat` |  |
| `cv2.multiply(src1, src2[, dst[, scale[, dtype]]]) -> dst` | `@cv.multiply(src1 : Mat, src2 : Mat, scale? : Double = 1.0, dtype? : Int = -1) -> Mat` |  |
| `cv2.norm(src1[, normType[, mask]]) -> retval` | `@cv.norm(src1 : Mat, norm_type? : Int = NORM_L2, mask? : Mat) -> Double` |  |
| `cv2.PCABackProject(data, mean, eigenvectors[, result]) -> result` | `@cv.pca_back_project(data : Mat, mean : Mat, eigenvectors : Mat) -> Mat` |  |
| `cv2.PCAProject(data, mean, eigenvectors[, result]) -> result` | `@cv.pca_project(data : Mat, mean : Mat, eigenvectors : Mat) -> Mat` |  |
| `cv2.perspectiveTransform(src, m[, dst]) -> dst` | `@cv.perspective_transform(src : Mat, m : Mat) -> Mat` |  |
| `cv2.phase(x, y[, angle[, angleInDegrees]]) -> angle` | `@cv.phase(x : Mat, y : Mat, angle_in_degrees? : Bool = false) -> Mat` |  |
| `cv2.pow(src, power[, dst]) -> dst` | `@cv.pow(src : Mat, power : Double) -> Mat` |  |
| `cv2.PSNR(src1, src2[, R]) -> retval` | `@cv.psnr(src1 : Mat, src2 : Mat, r? : Double = 255.0) -> Double` |  |
| `cv2.reduce(src, dim, rtype[, dst[, dtype]]) -> dst` | `@cv.reduce(src : Mat, dim : Int, rtype : Int, dtype? : Int = -1) -> Mat` |  |
| `cv2.reduceArgMax(src, axis[, dst[, lastIndex]]) -> dst` | `@cv.reduce_arg_max(src : Mat, axis : Int, last_index? : Bool = false) -> Mat` |  |
| `cv2.reduceArgMin(src, axis[, dst[, lastIndex]]) -> dst` | `@cv.reduce_arg_min(src : Mat, axis : Int, last_index? : Bool = false) -> Mat` |  |
| `cv2.repeat(src, ny, nx[, dst]) -> dst` | `@cv.repeat(src : Mat, ny : Int, nx : Int) -> Mat` |  |
| `cv2.reshape(src, newShape[, dst[, allowZero]]) -> dst` | `@cv.reshape(src : Mat, new_shape : Array[Int], allow_zero? : Bool = false) -> Mat` |  |
| `cv2.rotate(src, rotateCode[, dst]) -> dst` | `@cv.rotate(src : Mat, rotate_code : Int) -> Mat` |  |
| `cv2.scaleAdd(src1, alpha, src2[, dst]) -> dst` | `@cv.scale_add(src1 : Mat, alpha : Double, src2 : Mat) -> Mat` |  |
| `cv2.solve(src1, src2[, dst[, flags]]) -> retval, dst` | `@cv.solve(src1 : Mat, src2 : Mat, flags? : Int = DECOMP_LU) -> (Bool, Mat)` |  |
| `cv2.solveCubic(coeffs[, roots]) -> retval, roots` | `@cv.solve_cubic(coeffs : Mat) -> (Int, Mat)` |  |
| `cv2.solvePoly(coeffs[, roots[, maxIters]]) -> retval, roots` | `@cv.solve_poly(coeffs : Mat, max_iters? : Int = 300) -> (Double, Mat)` |  |
| `cv2.split(m[, mv]) -> mv` | `@cv.split(m : Mat) -> Array[Mat]` |  |
| `cv2.sqrt(src[, dst]) -> dst` | `@cv.sqrt(src : Mat) -> Mat` |  |
| `cv2.subtract(src1, src2[, dst[, mask[, dtype]]]) -> dst` | `@cv.subtract(src1 : Mat, src2 : Mat, mask? : Mat, dtype? : Int = -1) -> Mat` |  |
| `cv2.SVBackSubst(w, u, vt, rhs[, dst]) -> dst` | `@cv.sv_back_subst(w : Mat, u : Mat, vt : Mat, rhs : Mat) -> Mat` |  |
| `cv2.transform(src, m[, dst]) -> dst` | `@cv.transform(src : Mat, m : Mat) -> Mat` |  |
| `cv2.transpose(src[, dst]) -> dst` | `@cv.transpose(src : Mat) -> Mat` |  |
| `cv2.vconcat(src[, dst]) -> dst` | `@cv.vconcat(src : Array[Mat]) -> Mat` |  |
| `cv2.goodFeaturesToTrack(image, maxCorners, qualityLevel, minDistance[, corners[, mask[, blockSize[, useHarrisDetector[, k]]]]]) -> corners` | `@cv.good_features_to_track(image : Mat, max_corners : Int, quality_level : Double, min_distance : Double, mask? : Mat, block_size? : Int = 3, use_harris_detector? : Bool = false, k? : Double = 0.04) -> Mat` |  |
| `cv2.imread(filename[, flags]) -> retval` | `@cv.imread(filename : String, flags? : Int = IMREAD_COLOR_BGR) -> Mat` |  |
| `cv2.imwrite(filename, img[, params]) -> retval` | `@cv.imwrite(filename : String, img : Mat, params? : Array[Int] = []) -> Unit` |  |
| `cv2.imencode(ext, img[, params]) -> retval, buf` | `@cv.imencode(ext : String, img : Mat, params? : Array[Int] = []) -> Bytes` |  |
| `cv2.imdecode(buf, flags) -> retval` | `@cv.imdecode(buf : Mat, flags : Int) -> Mat` |  |
| `cv2.haveImageReader(filename) -> retval` | `@cv.have_image_reader(filename : String) -> Bool` |  |
| `cv2.haveImageWriter(filename) -> retval` | `@cv.have_image_writer(filename : String) -> Bool` |  |
| `cv2.imwritemulti(filename, img[, params]) -> retval` | `@cv.imwritemulti(filename : String, img : Array[Mat], params? : Array[Int] = []) -> Unit` |  |
| `cv2.boundingRect(array) -> retval` | `@cv.bounding_rect(array : Mat) -> Rect` |  |
| `cv2.contourArea(contour[, oriented]) -> retval` | `@cv.contour_area(contour : Mat, oriented? : Bool = false) -> Double` |  |
| `cv2.arcLength(curve, closed) -> retval` | `@cv.arc_length(curve : Mat, closed : Bool) -> Double` |  |
| `cv2.approxPolyDP(curve, epsilon, closed[, approxCurve]) -> approxCurve` | `@cv.approx_poly_dp(curve : Mat, epsilon : Double, closed : Bool) -> Mat` |  |
| `cv2.approxPolyN(curve, nsides[, approxCurve[, epsilon_percentage[, ensure_convex]]]) -> approxCurve` | `@cv.approx_poly_n(curve : Mat, nsides : Int, epsilon_percentage? : Float = -1.0, ensure_convex? : Bool = true) -> Mat` |  |
| `cv2.convexHull(points[, hull[, clockwise[, returnPoints]]]) -> hull` | `@cv.convex_hull(points : Mat, clockwise? : Bool = false, return_points? : Bool = true) -> Mat` |  |
| `cv2.convexityDefects(contour, convexhull[, convexityDefects]) -> convexityDefects` | `@cv.convexity_defects(contour : Mat, convexhull : Mat) -> Mat` |  |
| `cv2.fitLine(points, distType, param, reps, aeps[, line]) -> line` | `@cv.fit_line(points : Mat, dist_type : Int, param : Double, reps : Double, aeps : Double) -> Mat` |  |
| `cv2.getAffineTransform(src, dst) -> retval` | `@cv.get_affine_transform(src : Mat, dst : Mat) -> Mat` |  |
| `cv2.getRotationMatrix2D(center, angle, scale) -> retval` | `@cv.get_rotation_matrix2_d(center : Point2f, angle : Double, scale : Double) -> Mat` |  |
| `cv2.getPerspectiveTransform(src, dst[, solveMethod]) -> retval` | `@cv.get_perspective_transform(src : Mat, dst : Mat, solve_method? : Int = DECOMP_LU) -> Mat` |  |
| `cv2.invertAffineTransform(M[, iM]) -> iM` | `@cv.invert_affine_transform(m : Mat) -> Mat` |  |
| `cv2.isContourConvex(contour) -> retval` | `@cv.is_contour_convex(contour : Mat) -> Bool` |  |
| `cv2.matchShapes(contour1, contour2, method, parameter) -> retval` | `@cv.match_shapes(contour1 : Mat, contour2 : Mat, method_ : Int, parameter : Double) -> Double` |  |
| `cv2.moments(array[, binaryImage]) -> retval` | `@cv.moments(array : Mat, binary_image? : Bool = false) -> Moments` |  |
| `cv2.minEnclosingCircle(points) -> center, radius` | `@cv.min_enclosing_circle(points : Mat) -> (Point2f, Double)` |  |
| `cv2.minEnclosingConvexPolygon(points, k[, polygon]) -> retval, polygon` | `@cv.min_enclosing_convex_polygon(points : Mat, k : Int) -> (Double, Mat)` |  |
| `cv2.minEnclosingTriangle(points[, triangle]) -> retval, triangle` | `@cv.min_enclosing_triangle(points : Mat) -> (Double, Mat)` |  |
| `cv2.pointPolygonTest(contour, pt, measureDist) -> retval` | `@cv.point_polygon_test(contour : Mat, pt : Point2f, measure_dist : Bool) -> Double` |  |
| `cv2.currentUIFramework() -> retval` | `@cv.current_ui_framework() -> String` |  |

## Classes and factories (auto-generated)

| cv2 | MoonBit | notes |
|---|---|---|
| `cv2.createCLAHE([, clipLimit[, tileGridSize]]) -> retval` | `@cv.create_clahe(clip_limit? : Double = 40.0) -> CLAHE` | class factory |
| `cv2.ORB_create([, nfeatures[, scaleFactor[, nlevels[, edgeThreshold[, firstLevel[, WTA_K[, scoreType[, patchSize[, fastThreshold]]]]]]]]]) -> retval` | `@cv.orb_create(nfeatures? : Int = 500, scale_factor? : Float = 1.2, nlevels? : Int = 8, edge_threshold? : Int = 31, first_level? : Int = 0, wta_k? : Int = 2) -> ORB` | class factory |
| `cv2.SIFT_create([, nfeatures[, nOctaveLayers[, contrastThreshold[, edgeThreshold[, sigma[, enable_precise_upscale]]]]]]) -> retval` | `@cv.sift_create(nfeatures? : Int = 0, n_octave_layers? : Int = 3, contrast_threshold? : Double = 0.04, edge_threshold? : Double = 10.0, sigma? : Double = 1.6, enable_precise_upscale? : Bool = false) -> SIFT` | class factory |
| `cv2.createBackgroundSubtractorMOG2([, history[, varThreshold[, detectShadows]]]) -> retval` | `@cv.create_background_subtractor_mog2(history? : Int = 500, var_threshold? : Double = 16.0, detect_shadows? : Bool = true) -> BackgroundSubtractorMOG2` | class factory |
| `cv2.createBackgroundSubtractorKNN([, history[, dist2Threshold[, detectShadows]]]) -> retval` | `@cv.create_background_subtractor_knn(history? : Int = 500, dist2_threshold? : Double = 400.0, detect_shadows? : Bool = true) -> BackgroundSubtractorKNN` | class factory |
| `cv2.DISOpticalFlow_create([, preset]) -> retval` | `@cv.dis_optical_flow_create() -> DISOpticalFlow` | class factory |
| `cv2.FarnebackOpticalFlow_create([, numLevels[, pyrScale[, fastPyramids[, winSize[, numIters[, polyN[, polySigma[, flags]]]]]]]]) -> retval` | `@cv.farneback_optical_flow_create(num_levels? : Int = 5, pyr_scale? : Double = 0.5, fast_pyramids? : Bool = false, win_size? : Int = 13, num_iters? : Int = 10, poly_n? : Int = 5, poly_sigma? : Double = 1.1, flags? : Int = 0) -> FarnebackOpticalFlow` | class factory |
| `cv2.GFTTDetector_create([, maxCorners[, qualityLevel[, minDistance[, blockSize[, useHarrisDetector[, k]]]]]]) -> retval` | `@cv.gftt_detector_create(max_corners? : Int = 1000, quality_level? : Double = 0.01, min_distance? : Double = 1.0, block_size? : Int = 3, use_harris_detector? : Bool = false, k? : Double = 0.04) -> GFTTDetector` | class factory |
| `cv2.MSER_create([, delta[, min_area[, max_area[, max_variation[, min_diversity[, max_evolution[, area_threshold[, min_margin[, edge_blur_size]]]]]]]]]) -> retval` | `@cv.mser_create(delta? : Int = 5, min_area? : Int = 60, max_area? : Int = 14400, max_variation? : Double = 0.25, min_diversity? : Double = 0.2, max_evolution? : Int = 200, area_threshold? : Double = 1.01, min_margin? : Double = 0.003, edge_blur_size? : Int = 5) -> MSER` | class factory |
| `cv2.StereoBM_create([, numDisparities[, blockSize]]) -> retval` | `@cv.stereo_bm_create(num_disparities? : Int = 0, block_size? : Int = 21) -> StereoBM` | class factory |
| `cv2.VideoCapture() -> <VideoCapture object>` | `@cv.VideoCapture::new() -> VideoCapture` | constructor |
| `cv2.VideoCapture(filename[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_file(filename : String, api_preference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.VideoCapture(index[, apiPreference]) -> <VideoCapture object>` | `@cv.VideoCapture::new_from_index(index : Int, api_preference? : Int = CAP_ANY) -> VideoCapture` | constructor |
| `cv2.VideoWriter() -> <VideoWriter object>` | `@cv.VideoWriter::new() -> VideoWriter` | constructor |
| `cv2.VideoWriter(filename, fourcc, fps, frameSize[, isColor]) -> <VideoWriter object>` | `@cv.VideoWriter::new_from_file(filename : String, fourcc : Int, fps : Double, frame_size : Size, is_color? : Bool = true) -> VideoWriter` | constructor |
| `cv2.apply(src[, dst]) -> dst` | `@cv.CLAHE::apply(self : CLAHE, src : Mat) -> Mat` | |
| `cv2.setClipLimit(clipLimit) -> None` | `@cv.CLAHE::set_clip_limit(self : CLAHE, clip_limit : Double) -> Unit` | |
| `cv2.getClipLimit() -> retval` | `@cv.CLAHE::get_clip_limit(self : CLAHE) -> Double` | |
| `cv2.setTilesGridSize(tileGridSize) -> None` | `@cv.CLAHE::set_tiles_grid_size(self : CLAHE, tile_grid_size : Size) -> Unit` | |
| `cv2.getTilesGridSize() -> retval` | `@cv.CLAHE::get_tiles_grid_size(self : CLAHE) -> Size` | |
| `cv2.setBitShift(bitShift) -> None` | `@cv.CLAHE::set_bit_shift(self : CLAHE, bit_shift : Int) -> Unit` | |
| `cv2.getBitShift() -> retval` | `@cv.CLAHE::get_bit_shift(self : CLAHE) -> Int` | |
| `cv2.clear() -> None` | `@cv.CLAHE::clear(self : CLAHE) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.CLAHE::empty(self : CLAHE) -> Bool` | |
| `cv2.collectGarbage() -> None` | `@cv.CLAHE::collect_garbage(self : CLAHE) -> Unit` | |
| `cv2.getDefaultName() -> retval` | `@cv.CLAHE::get_default_name(self : CLAHE) -> String` | |
| `cv2.save(filename) -> None` | `@cv.CLAHE::save(self : CLAHE, filename : String) -> Unit` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.ORB::detect_and_compute(self : ORB, image : Mat, mask : Mat, use_provided_keypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.detect(image[, mask]) -> keypoints` | `@cv.ORB::detect(self : ORB, image : Mat, mask? : Mat) -> Array[KeyPoint]` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.ORB::compute(self : ORB, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.ORB::get_default_name(self : ORB) -> String` | |
| `cv2.descriptorSize() -> retval` | `@cv.ORB::descriptor_size(self : ORB) -> Int` | |
| `cv2.descriptorType() -> retval` | `@cv.ORB::descriptor_type(self : ORB) -> Int` | |
| `cv2.defaultNorm() -> retval` | `@cv.ORB::default_norm(self : ORB) -> Int` | |
| `cv2.clear() -> None` | `@cv.ORB::clear(self : ORB) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.ORB::empty(self : ORB) -> Bool` | |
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
| `cv2.detect(image[, mask]) -> keypoints` | `@cv.SIFT::detect(self : SIFT, image : Mat, mask? : Mat) -> Array[KeyPoint]` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.SIFT::compute(self : SIFT, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.getDefaultName() -> retval` | `@cv.SIFT::get_default_name(self : SIFT) -> String` | |
| `cv2.descriptorSize() -> retval` | `@cv.SIFT::descriptor_size(self : SIFT) -> Int` | |
| `cv2.descriptorType() -> retval` | `@cv.SIFT::descriptor_type(self : SIFT) -> Int` | |
| `cv2.defaultNorm() -> retval` | `@cv.SIFT::default_norm(self : SIFT) -> Int` | |
| `cv2.clear() -> None` | `@cv.SIFT::clear(self : SIFT) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.SIFT::empty(self : SIFT) -> Bool` | |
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
| `cv2.getBackendName() -> retval` | `@cv.VideoCapture::get_backend_name(self : VideoCapture) -> String` | |
| `cv2.apply(image[, fgmask[, learningRate]]) -> fgmask` | `@cv.BackgroundSubtractorMOG2::apply(self : BackgroundSubtractorMOG2, image : Mat, learning_rate? : Double = -1.0) -> Mat` | |
| `cv2.getBackgroundImage([, backgroundImage]) -> backgroundImage` | `@cv.BackgroundSubtractorMOG2::get_background_image(self : BackgroundSubtractorMOG2) -> Mat` | |
| `cv2.getHistory() -> retval` | `@cv.BackgroundSubtractorMOG2::get_history(self : BackgroundSubtractorMOG2) -> Int` | |
| `cv2.setHistory(history) -> None` | `@cv.BackgroundSubtractorMOG2::set_history(self : BackgroundSubtractorMOG2, history : Int) -> Unit` | |
| `cv2.getNMixtures() -> retval` | `@cv.BackgroundSubtractorMOG2::get_n_mixtures(self : BackgroundSubtractorMOG2) -> Int` | |
| `cv2.setNMixtures(nmixtures) -> None` | `@cv.BackgroundSubtractorMOG2::set_n_mixtures(self : BackgroundSubtractorMOG2, nmixtures : Int) -> Unit` | |
| `cv2.getVarThreshold() -> retval` | `@cv.BackgroundSubtractorMOG2::get_var_threshold(self : BackgroundSubtractorMOG2) -> Double` | |
| `cv2.setVarThreshold(varThreshold) -> None` | `@cv.BackgroundSubtractorMOG2::set_var_threshold(self : BackgroundSubtractorMOG2, var_threshold : Double) -> Unit` | |
| `cv2.getDetectShadows() -> retval` | `@cv.BackgroundSubtractorMOG2::get_detect_shadows(self : BackgroundSubtractorMOG2) -> Bool` | |
| `cv2.setDetectShadows(detectShadows) -> None` | `@cv.BackgroundSubtractorMOG2::set_detect_shadows(self : BackgroundSubtractorMOG2, detect_shadows : Bool) -> Unit` | |
| `cv2.getShadowValue() -> retval` | `@cv.BackgroundSubtractorMOG2::get_shadow_value(self : BackgroundSubtractorMOG2) -> Int` | |
| `cv2.setShadowValue(value) -> None` | `@cv.BackgroundSubtractorMOG2::set_shadow_value(self : BackgroundSubtractorMOG2, value : Int) -> Unit` | |
| `cv2.getShadowThreshold() -> retval` | `@cv.BackgroundSubtractorMOG2::get_shadow_threshold(self : BackgroundSubtractorMOG2) -> Double` | |
| `cv2.setShadowThreshold(threshold) -> None` | `@cv.BackgroundSubtractorMOG2::set_shadow_threshold(self : BackgroundSubtractorMOG2, threshold : Double) -> Unit` | |
| `cv2.getBackgroundRatio() -> retval` | `@cv.BackgroundSubtractorMOG2::get_background_ratio(self : BackgroundSubtractorMOG2) -> Double` | |
| `cv2.getVarThresholdGen() -> retval` | `@cv.BackgroundSubtractorMOG2::get_var_threshold_gen(self : BackgroundSubtractorMOG2) -> Double` | |
| `cv2.empty() -> retval` | `@cv.BackgroundSubtractorMOG2::empty(self : BackgroundSubtractorMOG2) -> Bool` | |
| `cv2.getDefaultName() -> retval` | `@cv.BackgroundSubtractorMOG2::get_default_name(self : BackgroundSubtractorMOG2) -> String` | |
| `cv2.apply(image[, fgmask[, learningRate]]) -> fgmask` | `@cv.BackgroundSubtractorKNN::apply(self : BackgroundSubtractorKNN, image : Mat, learning_rate? : Double = -1.0) -> Mat` | |
| `cv2.getBackgroundImage([, backgroundImage]) -> backgroundImage` | `@cv.BackgroundSubtractorKNN::get_background_image(self : BackgroundSubtractorKNN) -> Mat` | |
| `cv2.getHistory() -> retval` | `@cv.BackgroundSubtractorKNN::get_history(self : BackgroundSubtractorKNN) -> Int` | |
| `cv2.setHistory(history) -> None` | `@cv.BackgroundSubtractorKNN::set_history(self : BackgroundSubtractorKNN, history : Int) -> Unit` | |
| `cv2.getDetectShadows() -> retval` | `@cv.BackgroundSubtractorKNN::get_detect_shadows(self : BackgroundSubtractorKNN) -> Bool` | |
| `cv2.setDetectShadows(detectShadows) -> None` | `@cv.BackgroundSubtractorKNN::set_detect_shadows(self : BackgroundSubtractorKNN, detect_shadows : Bool) -> Unit` | |
| `cv2.getDist2Threshold() -> retval` | `@cv.BackgroundSubtractorKNN::get_dist2_threshold(self : BackgroundSubtractorKNN) -> Double` | |
| `cv2.setDist2Threshold(_dist2Threshold) -> None` | `@cv.BackgroundSubtractorKNN::set_dist2_threshold(self : BackgroundSubtractorKNN, _dist2_threshold : Double) -> Unit` | |
| `cv2.getNSamples() -> retval` | `@cv.BackgroundSubtractorKNN::get_n_samples(self : BackgroundSubtractorKNN) -> Int` | |
| `cv2.setNSamples(_nN) -> None` | `@cv.BackgroundSubtractorKNN::set_n_samples(self : BackgroundSubtractorKNN, _n_n : Int) -> Unit` | |
| `cv2.getkNNSamples() -> retval` | `@cv.BackgroundSubtractorKNN::getk_nn_samples(self : BackgroundSubtractorKNN) -> Int` | |
| `cv2.setkNNSamples(_nkNN) -> None` | `@cv.BackgroundSubtractorKNN::setk_nn_samples(self : BackgroundSubtractorKNN, _nk_nn : Int) -> Unit` | |
| `cv2.getShadowValue() -> retval` | `@cv.BackgroundSubtractorKNN::get_shadow_value(self : BackgroundSubtractorKNN) -> Int` | |
| `cv2.setShadowValue(value) -> None` | `@cv.BackgroundSubtractorKNN::set_shadow_value(self : BackgroundSubtractorKNN, value : Int) -> Unit` | |
| `cv2.getShadowThreshold() -> retval` | `@cv.BackgroundSubtractorKNN::get_shadow_threshold(self : BackgroundSubtractorKNN) -> Double` | |
| `cv2.setShadowThreshold(threshold) -> None` | `@cv.BackgroundSubtractorKNN::set_shadow_threshold(self : BackgroundSubtractorKNN, threshold : Double) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.BackgroundSubtractorKNN::empty(self : BackgroundSubtractorKNN) -> Bool` | |
| `cv2.getDefaultName() -> retval` | `@cv.BackgroundSubtractorKNN::get_default_name(self : BackgroundSubtractorKNN) -> String` | |
| `cv2.getPatchSize() -> retval` | `@cv.DISOpticalFlow::get_patch_size(self : DISOpticalFlow) -> Int` | |
| `cv2.setPatchSize(val) -> None` | `@cv.DISOpticalFlow::set_patch_size(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getPatchStride() -> retval` | `@cv.DISOpticalFlow::get_patch_stride(self : DISOpticalFlow) -> Int` | |
| `cv2.setPatchStride(val) -> None` | `@cv.DISOpticalFlow::set_patch_stride(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getFinestScale() -> retval` | `@cv.DISOpticalFlow::get_finest_scale(self : DISOpticalFlow) -> Int` | |
| `cv2.setFinestScale(val) -> None` | `@cv.DISOpticalFlow::set_finest_scale(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getCoarsestScale() -> retval` | `@cv.DISOpticalFlow::get_coarsest_scale(self : DISOpticalFlow) -> Int` | |
| `cv2.setCoarsestScale(val) -> None` | `@cv.DISOpticalFlow::set_coarsest_scale(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getGradientDescentIterations() -> retval` | `@cv.DISOpticalFlow::get_gradient_descent_iterations(self : DISOpticalFlow) -> Int` | |
| `cv2.setGradientDescentIterations(val) -> None` | `@cv.DISOpticalFlow::set_gradient_descent_iterations(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getVariationalRefinementIterations() -> retval` | `@cv.DISOpticalFlow::get_variational_refinement_iterations(self : DISOpticalFlow) -> Int` | |
| `cv2.setVariationalRefinementIterations(val) -> None` | `@cv.DISOpticalFlow::set_variational_refinement_iterations(self : DISOpticalFlow, val : Int) -> Unit` | |
| `cv2.getUseMeanNormalization() -> retval` | `@cv.DISOpticalFlow::get_use_mean_normalization(self : DISOpticalFlow) -> Bool` | |
| `cv2.setUseMeanNormalization(val) -> None` | `@cv.DISOpticalFlow::set_use_mean_normalization(self : DISOpticalFlow, val : Bool) -> Unit` | |
| `cv2.getUseSpatialPropagation() -> retval` | `@cv.DISOpticalFlow::get_use_spatial_propagation(self : DISOpticalFlow) -> Bool` | |
| `cv2.setUseSpatialPropagation(val) -> None` | `@cv.DISOpticalFlow::set_use_spatial_propagation(self : DISOpticalFlow, val : Bool) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.DISOpticalFlow::empty(self : DISOpticalFlow) -> Bool` | |
| `cv2.getDefaultName() -> retval` | `@cv.DISOpticalFlow::get_default_name(self : DISOpticalFlow) -> String` | |
| `cv2.getNumLevels() -> retval` | `@cv.FarnebackOpticalFlow::get_num_levels(self : FarnebackOpticalFlow) -> Int` | |
| `cv2.setNumLevels(numLevels) -> None` | `@cv.FarnebackOpticalFlow::set_num_levels(self : FarnebackOpticalFlow, num_levels : Int) -> Unit` | |
| `cv2.getPyrScale() -> retval` | `@cv.FarnebackOpticalFlow::get_pyr_scale(self : FarnebackOpticalFlow) -> Double` | |
| `cv2.setPyrScale(pyrScale) -> None` | `@cv.FarnebackOpticalFlow::set_pyr_scale(self : FarnebackOpticalFlow, pyr_scale : Double) -> Unit` | |
| `cv2.getFastPyramids() -> retval` | `@cv.FarnebackOpticalFlow::get_fast_pyramids(self : FarnebackOpticalFlow) -> Bool` | |
| `cv2.setFastPyramids(fastPyramids) -> None` | `@cv.FarnebackOpticalFlow::set_fast_pyramids(self : FarnebackOpticalFlow, fast_pyramids : Bool) -> Unit` | |
| `cv2.getWinSize() -> retval` | `@cv.FarnebackOpticalFlow::get_win_size(self : FarnebackOpticalFlow) -> Int` | |
| `cv2.setWinSize(winSize) -> None` | `@cv.FarnebackOpticalFlow::set_win_size(self : FarnebackOpticalFlow, win_size : Int) -> Unit` | |
| `cv2.getNumIters() -> retval` | `@cv.FarnebackOpticalFlow::get_num_iters(self : FarnebackOpticalFlow) -> Int` | |
| `cv2.setNumIters(numIters) -> None` | `@cv.FarnebackOpticalFlow::set_num_iters(self : FarnebackOpticalFlow, num_iters : Int) -> Unit` | |
| `cv2.getPolyN() -> retval` | `@cv.FarnebackOpticalFlow::get_poly_n(self : FarnebackOpticalFlow) -> Int` | |
| `cv2.setPolyN(polyN) -> None` | `@cv.FarnebackOpticalFlow::set_poly_n(self : FarnebackOpticalFlow, poly_n : Int) -> Unit` | |
| `cv2.getPolySigma() -> retval` | `@cv.FarnebackOpticalFlow::get_poly_sigma(self : FarnebackOpticalFlow) -> Double` | |
| `cv2.setPolySigma(polySigma) -> None` | `@cv.FarnebackOpticalFlow::set_poly_sigma(self : FarnebackOpticalFlow, poly_sigma : Double) -> Unit` | |
| `cv2.getFlags() -> retval` | `@cv.FarnebackOpticalFlow::get_flags(self : FarnebackOpticalFlow) -> Int` | |
| `cv2.setFlags(flags) -> None` | `@cv.FarnebackOpticalFlow::set_flags(self : FarnebackOpticalFlow, flags : Int) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.FarnebackOpticalFlow::empty(self : FarnebackOpticalFlow) -> Bool` | |
| `cv2.getDefaultName() -> retval` | `@cv.FarnebackOpticalFlow::get_default_name(self : FarnebackOpticalFlow) -> String` | |
| `cv2.detect(image[, mask]) -> keypoints` | `@cv.GFTTDetector::detect(self : GFTTDetector, image : Mat, mask? : Mat) -> Array[KeyPoint]` | |
| `cv2.detectAndCompute(image, mask[, descriptors[, useProvidedKeypoints]]) -> keypoints, descriptors` | `@cv.GFTTDetector::detect_and_compute(self : GFTTDetector, image : Mat, mask : Mat, use_provided_keypoints? : Bool = false) -> (Array[KeyPoint], Mat)` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.GFTTDetector::compute(self : GFTTDetector, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.descriptorSize() -> retval` | `@cv.GFTTDetector::descriptor_size(self : GFTTDetector) -> Int` | |
| `cv2.descriptorType() -> retval` | `@cv.GFTTDetector::descriptor_type(self : GFTTDetector) -> Int` | |
| `cv2.defaultNorm() -> retval` | `@cv.GFTTDetector::default_norm(self : GFTTDetector) -> Int` | |
| `cv2.getMaxFeatures() -> retval` | `@cv.GFTTDetector::get_max_features(self : GFTTDetector) -> Int` | |
| `cv2.setMaxFeatures(maxFeatures) -> None` | `@cv.GFTTDetector::set_max_features(self : GFTTDetector, max_features : Int) -> Unit` | |
| `cv2.getQualityLevel() -> retval` | `@cv.GFTTDetector::get_quality_level(self : GFTTDetector) -> Double` | |
| `cv2.setQualityLevel(qlevel) -> None` | `@cv.GFTTDetector::set_quality_level(self : GFTTDetector, qlevel : Double) -> Unit` | |
| `cv2.getMinDistance() -> retval` | `@cv.GFTTDetector::get_min_distance(self : GFTTDetector) -> Double` | |
| `cv2.setMinDistance(minDistance) -> None` | `@cv.GFTTDetector::set_min_distance(self : GFTTDetector, min_distance : Double) -> Unit` | |
| `cv2.getBlockSize() -> retval` | `@cv.GFTTDetector::get_block_size(self : GFTTDetector) -> Int` | |
| `cv2.setBlockSize(blockSize) -> None` | `@cv.GFTTDetector::set_block_size(self : GFTTDetector, block_size : Int) -> Unit` | |
| `cv2.getHarrisDetector() -> retval` | `@cv.GFTTDetector::get_harris_detector(self : GFTTDetector) -> Bool` | |
| `cv2.setHarrisDetector(val) -> None` | `@cv.GFTTDetector::set_harris_detector(self : GFTTDetector, val : Bool) -> Unit` | |
| `cv2.getK() -> retval` | `@cv.GFTTDetector::get_k(self : GFTTDetector) -> Double` | |
| `cv2.setK(k) -> None` | `@cv.GFTTDetector::set_k(self : GFTTDetector, k : Double) -> Unit` | |
| `cv2.getGradientSize() -> retval` | `@cv.GFTTDetector::get_gradient_size(self : GFTTDetector) -> Int` | |
| `cv2.setGradientSize(gradientSize_) -> None` | `@cv.GFTTDetector::set_gradient_size(self : GFTTDetector, gradient_size_ : Int) -> Unit` | |
| `cv2.clear() -> None` | `@cv.GFTTDetector::clear(self : GFTTDetector) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.GFTTDetector::empty(self : GFTTDetector) -> Bool` | |
| `cv2.detect(image[, mask]) -> keypoints` | `@cv.MSER::detect(self : MSER, image : Mat, mask? : Mat) -> Array[KeyPoint]` | |
| `cv2.compute(image, keypoints[, descriptors]) -> keypoints, descriptors` | `@cv.MSER::compute(self : MSER, image : Mat, keypoints_in : Array[KeyPoint]) -> (Array[KeyPoint], Mat)` | |
| `cv2.descriptorSize() -> retval` | `@cv.MSER::descriptor_size(self : MSER) -> Int` | |
| `cv2.descriptorType() -> retval` | `@cv.MSER::descriptor_type(self : MSER) -> Int` | |
| `cv2.defaultNorm() -> retval` | `@cv.MSER::default_norm(self : MSER) -> Int` | |
| `cv2.getDelta() -> retval` | `@cv.MSER::get_delta(self : MSER) -> Int` | |
| `cv2.setDelta(delta) -> None` | `@cv.MSER::set_delta(self : MSER, delta : Int) -> Unit` | |
| `cv2.getMinArea() -> retval` | `@cv.MSER::get_min_area(self : MSER) -> Int` | |
| `cv2.setMinArea(minArea) -> None` | `@cv.MSER::set_min_area(self : MSER, min_area : Int) -> Unit` | |
| `cv2.getMaxArea() -> retval` | `@cv.MSER::get_max_area(self : MSER) -> Int` | |
| `cv2.setMaxArea(maxArea) -> None` | `@cv.MSER::set_max_area(self : MSER, max_area : Int) -> Unit` | |
| `cv2.getMaxVariation() -> retval` | `@cv.MSER::get_max_variation(self : MSER) -> Double` | |
| `cv2.setMaxVariation(maxVariation) -> None` | `@cv.MSER::set_max_variation(self : MSER, max_variation : Double) -> Unit` | |
| `cv2.getMinDiversity() -> retval` | `@cv.MSER::get_min_diversity(self : MSER) -> Double` | |
| `cv2.setMinDiversity(minDiversity) -> None` | `@cv.MSER::set_min_diversity(self : MSER, min_diversity : Double) -> Unit` | |
| `cv2.getPass2Only() -> retval` | `@cv.MSER::get_pass2_only(self : MSER) -> Bool` | |
| `cv2.setPass2Only(f) -> None` | `@cv.MSER::set_pass2_only(self : MSER, f : Bool) -> Unit` | |
| `cv2.clear() -> None` | `@cv.MSER::clear(self : MSER) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.MSER::empty(self : MSER) -> Bool` | |
| `cv2.open(filename, fourcc, fps, frameSize[, isColor]) -> retval` | `@cv.VideoWriter::open(self : VideoWriter, filename : String, fourcc : Int, fps : Double, frame_size : Size, is_color? : Bool = true) -> Bool` | |
| `cv2.isOpened() -> retval` | `@cv.VideoWriter::is_opened(self : VideoWriter) -> Bool` | |
| `cv2.write(image) -> retval` | `@cv.VideoWriter::write(self : VideoWriter, image : Mat) -> Bool` | |
| `cv2.get(propId) -> retval` | `@cv.VideoWriter::get(self : VideoWriter, prop_id : Int) -> Double` | |
| `cv2.set(propId, value) -> retval` | `@cv.VideoWriter::set(self : VideoWriter, prop_id : Int, value : Double) -> Bool` | |
| `cv2.release() -> None` | `@cv.VideoWriter::release(self : VideoWriter) -> Unit` | |
| `cv2.getBackendName() -> retval` | `@cv.VideoWriter::get_backend_name(self : VideoWriter) -> String` | |
| `cv2.compute(left, right[, disparity]) -> disparity` | `@cv.StereoBM::compute(self : StereoBM, left : Mat, right : Mat) -> Mat` | |
| `cv2.getBlockSize() -> retval` | `@cv.StereoBM::get_block_size(self : StereoBM) -> Int` | |
| `cv2.setBlockSize(blockSize) -> None` | `@cv.StereoBM::set_block_size(self : StereoBM, block_size : Int) -> Unit` | |
| `cv2.getNumDisparities() -> retval` | `@cv.StereoBM::get_num_disparities(self : StereoBM) -> Int` | |
| `cv2.setNumDisparities(numDisparities) -> None` | `@cv.StereoBM::set_num_disparities(self : StereoBM, num_disparities : Int) -> Unit` | |
| `cv2.getMinDisparity() -> retval` | `@cv.StereoBM::get_min_disparity(self : StereoBM) -> Int` | |
| `cv2.setMinDisparity(minDisparity) -> None` | `@cv.StereoBM::set_min_disparity(self : StereoBM, min_disparity : Int) -> Unit` | |
| `cv2.getDisp12MaxDiff() -> retval` | `@cv.StereoBM::get_disp12_max_diff(self : StereoBM) -> Int` | |
| `cv2.setDisp12MaxDiff(disp12MaxDiff) -> None` | `@cv.StereoBM::set_disp12_max_diff(self : StereoBM, disp12_max_diff : Int) -> Unit` | |
| `cv2.getPreFilterCap() -> retval` | `@cv.StereoBM::get_pre_filter_cap(self : StereoBM) -> Int` | |
| `cv2.setPreFilterCap(preFilterCap) -> None` | `@cv.StereoBM::set_pre_filter_cap(self : StereoBM, pre_filter_cap : Int) -> Unit` | |
| `cv2.getPreFilterSize() -> retval` | `@cv.StereoBM::get_pre_filter_size(self : StereoBM) -> Int` | |
| `cv2.setPreFilterSize(preFilterSize) -> None` | `@cv.StereoBM::set_pre_filter_size(self : StereoBM, pre_filter_size : Int) -> Unit` | |
| `cv2.getPreFilterType() -> retval` | `@cv.StereoBM::get_pre_filter_type(self : StereoBM) -> Int` | |
| `cv2.setPreFilterType(preFilterType) -> None` | `@cv.StereoBM::set_pre_filter_type(self : StereoBM, pre_filter_type : Int) -> Unit` | |
| `cv2.getTextureThreshold() -> retval` | `@cv.StereoBM::get_texture_threshold(self : StereoBM) -> Int` | |
| `cv2.setTextureThreshold(textureThreshold) -> None` | `@cv.StereoBM::set_texture_threshold(self : StereoBM, texture_threshold : Int) -> Unit` | |
| `cv2.getUniquenessRatio() -> retval` | `@cv.StereoBM::get_uniqueness_ratio(self : StereoBM) -> Int` | |
| `cv2.setUniquenessRatio(uniquenessRatio) -> None` | `@cv.StereoBM::set_uniqueness_ratio(self : StereoBM, uniqueness_ratio : Int) -> Unit` | |
| `cv2.getSpeckleWindowSize() -> retval` | `@cv.StereoBM::get_speckle_window_size(self : StereoBM) -> Int` | |
| `cv2.setSpeckleWindowSize(speckleWindowSize) -> None` | `@cv.StereoBM::set_speckle_window_size(self : StereoBM, speckle_window_size : Int) -> Unit` | |
| `cv2.getSpeckleRange() -> retval` | `@cv.StereoBM::get_speckle_range(self : StereoBM) -> Int` | |
| `cv2.setSpeckleRange(speckleRange) -> None` | `@cv.StereoBM::set_speckle_range(self : StereoBM, speckle_range : Int) -> Unit` | |
| `cv2.empty() -> retval` | `@cv.StereoBM::empty(self : StereoBM) -> Bool` | |
| `cv2.getDefaultName() -> retval` | `@cv.StereoBM::get_default_name(self : StereoBM) -> String` | |
