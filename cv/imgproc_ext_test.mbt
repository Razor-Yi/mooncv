///|
test "imgproc ext: filters, kernels, pyramids and integral" {
  let gray_data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c\x0d\x0e\x0f\x10"
  let gray = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, gray_data)

  let boxed = try! @cv.box_filter(gray, -1, { width: 3, height: 3 })
  assert_eq(boxed.rows(), 4)
  assert_eq(boxed.cols(), 4)
  let sqr = try! @cv.sqr_box_filter(gray, -1, { width: 3, height: 3 })
  assert_eq(sqr.rows(), 4)

  let gauss = try! @cv.get_gaussian_kernel(5, 1.0)
  assert_eq(gauss.rows(), 5)
  assert_eq(gauss.cols(), 1)
  let gabor = try! @cv.get_gabor_kernel(
    { width: 5, height: 5 },
    1.0,
    0.0,
    1.0,
    1.0,
  )
  assert_eq(gabor.rows(), 5)
  assert_eq(gabor.cols(), 5)

  let patch = try! @cv.get_rect_sub_pix(
    gray,
    { width: 2, height: 2 },
    { x: 1.5, y: 1.5 },
  )
  assert_eq(patch.rows(), 2)
  assert_eq(patch.cols(), 2)

  let down = try! @cv.pyr_down(gray)
  assert_eq(down.rows(), 2)
  assert_eq(down.cols(), 2)
  let up = try! @cv.pyr_up(gray)
  assert_eq(up.rows(), 8)
  assert_eq(up.cols(), 8)

  let integ = try! @cv.integral(gray)
  assert_eq(integ.rows(), 5)
  assert_eq(integ.cols(), 5)

  let hann = try! @cv.create_hanning_window(
    { width: 4, height: 4 },
    @cv.CV_32FC1,
  )
  assert_eq(hann.rows(), 4)
  assert_eq(hann.cols(), 4)

  let stacked = try! @cv.stack_blur(gray, { width: 3, height: 3 })
  assert_eq(stacked.rows(), 4)
  assert_eq(stacked.cols(), 4)

  let scaled = try! @cv.get_font_scale_from_height(
    @cv.FONT_HERSHEY_SIMPLEX,
    20,
  )
  assert_true(scaled > 0.0)
}

///|
test "imgproc ext: connected components and distance transform" {
  let bin_data : Bytes = b"\x00\x00\x00\x00\x00\xff\xff\x00\x00\xff\xff\x00\x00\x00\x00\x00"
  let bin = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, bin_data)
  let (n, labels) = try! @cv.connected_components(bin, connectivity=4)
  assert_eq(n, 2)
  assert_eq(labels.rows(), 4)
  assert_eq(labels.cols(), 4)
  assert_eq(labels.typ(), @cv.CV_32S)

  let dist = try! @cv.distance_transform(
    bin,
    @cv.DIST_L2,
    @cv.DIST_MASK_3,
  )
  assert_eq(dist.rows(), 4)
  assert_eq(dist.cols(), 4)
  assert_eq(dist.typ(), @cv.CV_32F)

  let (link_contours, _) = try! @cv.find_contours_link_runs(bin)
  assert_true(link_contours.length() >= 1)
}

///|
test "imgproc ext: corners, colormap and histograms" {
  let gray_data : Bytes = b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c\x0d\x0e\x0f\x10"
  let gray = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, gray_data)

  let corners = try! @cv.corner_harris(gray, 2, 3, 0.04)
  assert_eq(corners.rows(), 4)
  assert_eq(corners.cols(), 4)
  assert_eq(corners.channels(), 1)
  let mineig = try! @cv.corner_min_eigen_val(gray, 2)
  assert_eq(mineig.rows(), 4)
  let eigvecs = try! @cv.corner_eigen_vals_and_vecs(gray, 2, 3)
  assert_eq(eigvecs.rows(), 4)

  let colored = try! @cv.apply_color_map(gray, @cv.COLORMAP_JET)
  assert_eq(colored.rows(), 4)
  assert_eq(colored.cols(), 4)
  assert_eq(colored.channels(), 3)

  let mask_data : Bytes = b"\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff\xff"
  let mask = try! @cv.Mat::from_bytes(4, 4, @cv.CV_8UC1, mask_data)
  let ranges : Array[Float] = [0.0, 256.0]
  let hist = try! @cv.calc_hist([gray], [0], mask, [256], ranges)
  assert_eq(hist.rows(), 1)
  assert_eq(hist.cols(), 256)
  let corr = try! @cv.compare_hist(hist, hist, @cv.HISTCMP_CORREL)
  assert_true(corr > 0.999)
  let back = try! @cv.calc_back_project([gray], [0], hist, ranges, 1.0)
  assert_eq(back.rows(), 4)
  assert_eq(back.cols(), 4)
}

///|
test "imgproc ext: drawing into Mat and Mat::roi" {
  let canvas = try! @cv.Mat::zeros(32, 32, @cv.CV_8UC1)
  let white : @cv.Scalar = { v0: 255.0, v1: 255.0, v2: 255.0, v3: 255.0 }
  let drawn = try! @cv.circle(
    canvas,
    { x: 16, y: 16 },
    8,
    white,
    thickness=2,
  )
  assert_eq(drawn.rows(), 32)
  let n = @cv.count_non_zero(drawn)
  assert_true(n > 0)
  let n2 = @cv.count_non_zero(canvas)
  assert_eq(n, n2)

  let labeled = try! @cv.put_text(
    canvas,
    "A",
    { x: 2, y: 28 },
    @cv.FONT_HERSHEY_SIMPLEX,
    0.5,
    white,
  )
  let n3 = @cv.count_non_zero(labeled)
  assert_true(n3 > n)

  let roi = try! canvas.roi(8, 8, 16, 16)
  assert_eq(roi.rows(), 16)
  assert_eq(roi.cols(), 16)
  let bad = try {
    let _ = canvas.roi(30, 30, 10, 10)
    false
  } catch {
    @cv.CvError(_, _, _) => true
  }
  assert_true(bad)
}
