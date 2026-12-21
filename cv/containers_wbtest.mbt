///|
test "runtime containers: point/contours builders and empty_mat" {
  let pts : Array[Point] = [{ x: 1, y: 2 }, { x: 3, y: 4 }]
  let plist = build_point_list(pts)
  free_point_list(plist)
  let contours : Array[Array[Point]] = [
    [{ x: 0, y: 0 }],
    [{ x: 1, y: 1 }, { x: 2, y: 2 }],
  ]
  let clist = build_contours_list(contours)
  free_contours_list(clist)
  let empty = empty_mat()
  assert_true(empty.is_empty())
}
