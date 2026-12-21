///|
test "generated class: CLAHE factory + methods" {
  let clahe = try! @cv.create_clahe(clip_limit=2.0)
  assert_eq(try! clahe.get_clip_limit(), 2.0)
  try! clahe.set_clip_limit(3.5)
  assert_eq(try! clahe.get_clip_limit(), 3.5)
  let grid : @cv.Size = { width: 4, height: 4 }
  try! clahe.set_tiles_grid_size(grid)
  let actual = try! clahe.get_tiles_grid_size()
  assert_eq(actual.width, 4)
  assert_eq(actual.height, 4)
  let img = try! @cv.Mat::zeros(8, 8, @cv.CV_8UC1)
  let out = try! clahe.apply(img)
  assert_eq(out.rows(), 8)
  assert_eq(out.cols(), 8)
  assert_eq(out.channels(), 1)
  assert_eq(try! out.to_bytes().length(), 64)
  let name = try! clahe.get_default_name()
  assert_true(name.length() > 0)
}

///|
test "generated class: ORB factory + getters/setters" {
  let orb = try! @cv.orb_create(nfeatures=50)
  assert_eq(try! orb.descriptor_size(), 32)
  assert_eq(try! orb.get_max_features(), 50)
  try! orb.set_max_features(120)
  assert_eq(try! orb.get_max_features(), 120)
  try! orb.set_scale_factor(1.5)
  assert_eq(try! orb.get_scale_factor(), 1.5)
  try! orb.set_n_levels(4)
  assert_eq(try! orb.get_n_levels(), 4)
  try! orb.set_edge_threshold(17)
  assert_eq(try! orb.get_edge_threshold(), 17)
  try! orb.set_first_level(1)
  assert_eq(try! orb.get_first_level(), 1)
  try! orb.set_wta_k(3)
  assert_eq(try! orb.get_wta_k(), 3)
  try! orb.set_patch_size(15)
  assert_eq(try! orb.get_patch_size(), 15)
  try! orb.set_fast_threshold(10)
  assert_eq(try! orb.get_fast_threshold(), 10)
}
