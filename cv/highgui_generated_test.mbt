///|
test "generated highgui: currentUIFramework returns String" {
  let name = try! @cv.currentUIFramework()
  let _ = name.length()
}
