///|
test "generated class: CLAHE factory + methods" {
  let clahe = try! @cv.createCLAHE(clipLimit=2.0)
  assert_eq(try! clahe.getClipLimit(), 2.0)
  try! clahe.setClipLimit(3.5)
  assert_eq(try! clahe.getClipLimit(), 3.5)
  let grid : @cv.Size = { width: 4, height: 4 }
  try! clahe.setTilesGridSize(grid)
  let actual = try! clahe.getTilesGridSize()
  assert_eq(actual.width, 4)
  assert_eq(actual.height, 4)
  let img = try! @cv.Mat::zeros(8, 8, @cv.CV_8UC1)
  let out = try! clahe.apply(img)
  assert_eq(out.rows(), 8)
  assert_eq(out.cols(), 8)
  assert_eq(out.channels(), 1)
  assert_eq(try! out.to_bytes().length(), 64)
}

///|
test "generated class: ORB factory + getters/setters" {
  let orb = try! @cv.orb_create(nfeatures=50)
  assert_eq(try! orb.getMaxFeatures(), 50)
  try! orb.setMaxFeatures(120)
  assert_eq(try! orb.getMaxFeatures(), 120)
  try! orb.setScaleFactor(1.5)
  assert_eq(try! orb.getScaleFactor(), 1.5)
  try! orb.setNLevels(4)
  assert_eq(try! orb.getNLevels(), 4)
  try! orb.setEdgeThreshold(17)
  assert_eq(try! orb.getEdgeThreshold(), 17)
  try! orb.setFirstLevel(1)
  assert_eq(try! orb.getFirstLevel(), 1)
  try! orb.setWTA_K(3)
  assert_eq(try! orb.getWTA_K(), 3)
  try! orb.setPatchSize(15)
  assert_eq(try! orb.getPatchSize(), 15)
  try! orb.setFastThreshold(10)
  assert_eq(try! orb.getFastThreshold(), 10)
}
