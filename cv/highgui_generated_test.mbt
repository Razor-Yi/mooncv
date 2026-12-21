///|
test "generated highgui: current_ui_framework returns String" {
  let name = try! @cv.current_ui_framework()
  let _ = name.length()
}
