///|
test "class ext: BackgroundSubtractorMOG2 and KNN" {
  let mog2 = try! @cv.create_background_subtractor_mog2(
    history=100,
    var_threshold=16.0,
    detect_shadows=false,
  )
  assert_eq(try! mog2.get_history(), 100)
  try! mog2.set_history(50)
  assert_eq(try! mog2.get_history(), 50)
  assert_eq(try! mog2.get_detect_shadows(), false)
  let _ = try! mog2.get_default_name()

  let img = try! @cv.Mat::zeros(16, 16, @cv.CV_8UC1)
  let fg = try! mog2.apply(img)
  assert_eq(fg.rows(), 16)
  assert_eq(fg.cols(), 16)
  let bg = try! mog2.get_background_image()
  assert_eq(bg.rows(), 16)

  let knn = try! @cv.create_background_subtractor_knn(
    history=80,
    dist2_threshold=400.0,
    detect_shadows=false,
  )
  assert_eq(try! knn.get_history(), 80)
  try! knn.set_history(60)
  assert_eq(try! knn.get_history(), 60)
  let fg2 = try! knn.apply(img)
  assert_eq(fg2.rows(), 16)
  assert_eq(fg2.cols(), 16)
}

///|
test "class ext: DISOpticalFlow and FarnebackOpticalFlow parameters" {
  let dis = try! @cv.dis_optical_flow_create()
  let ps = try! dis.get_patch_size()
  try! dis.set_patch_size(12)
  assert_eq(try! dis.get_patch_size(), 12)
  try! dis.set_patch_stride(ps)
  assert_eq(try! dis.get_patch_stride(), ps)
  try! dis.set_use_mean_normalization(false)
  assert_eq(try! dis.get_use_mean_normalization(), false)
  try! dis.set_use_spatial_propagation(true)
  assert_eq(try! dis.get_use_spatial_propagation(), true)
  let _ = try! dis.get_default_name()

  let fb = try! @cv.farneback_optical_flow_create(
    num_levels=4,
    pyr_scale=0.5,
    win_size=13,
  )
  assert_eq(try! fb.get_num_levels(), 4)
  let pyr_scale = try! fb.get_pyr_scale()
  assert_true(pyr_scale > 0.49 && pyr_scale < 0.51)
  try! fb.set_num_iters(7)
  assert_eq(try! fb.get_num_iters(), 7)
  try! fb.set_win_size(11)
  assert_eq(try! fb.get_win_size(), 11)
  let _ = try! fb.get_default_name()
}

///|
test "class ext: VideoWriter basic lifecycle" {
  let writer = try! @cv.VideoWriter::new()
  assert_eq(try! writer.is_opened(), false)
  try! writer.release()
}

///|
test "class ext: StereoBM parameters" {
  let bm = try! @cv.stereo_bm_create(num_disparities=16, block_size=15)
  try! bm.set_num_disparities(16)
  assert_eq(try! bm.get_num_disparities(), 16)
  try! bm.set_block_size(15)
  assert_eq(try! bm.get_block_size(), 15)
  try! bm.set_min_disparity(-2)
  assert_eq(try! bm.get_min_disparity(), -2)
  let _ = try! bm.get_default_name()
}
