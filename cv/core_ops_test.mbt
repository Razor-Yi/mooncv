///|
test "core ops: arithmetic, comparison and logical" {
  let a = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x03\x04")
  let b = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x04\x03\x02\x01")

  let sum = try! @cv.add(a, b)
  assert_eq(try! sum.to_bytes(), b"\x05\x05\x05\x05")
  let diff = try! @cv.subtract(a, b)
  assert_eq(try! diff.to_bytes(), b"\x00\x00\x01\x03")
  let adiff = try! @cv.absdiff(a, b)
  assert_eq(try! adiff.to_bytes(), b"\x03\x01\x01\x03")
  let weighted = try! @cv.add_weighted(a, 2.0, b, 0.0, 0.0)
  assert_eq(try! weighted.to_bytes(), b"\x02\x04\x06\x08")
  let scaled = try! @cv.scale_add(a, 2.0, b)
  assert_eq(try! scaled.to_bytes(), b"\x06\x07\x08\x09")
  let mn = try! @cv.min(a, b)
  assert_eq(try! mn.to_bytes(), b"\x01\x02\x02\x01")
  let mx = try! @cv.max(a, b)
  assert_eq(try! mx.to_bytes(), b"\x04\x03\x03\x04")
  let prod = try! @cv.multiply(a, b)
  assert_eq(try! prod.to_bytes(), b"\x04\x06\x06\x04")
  let quot = try! @cv.divide(a, b)
  assert_eq(quot.rows(), 2)
  assert_eq(quot.cols(), 2)

  let all_ff = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_8UC1,
    b"\xff\xff\xff\xff",
  )
  let masked_sum = try! @cv.add(a, b, mask=all_ff)
  assert_eq(try! masked_sum.to_bytes(), b"\x05\x05\x05\x05")

  let c = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x04\x08")
  let d = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x03\x06\x0c\x18")
  let band = try! @cv.bitwise_and(c, d)
  assert_eq(try! band.to_bytes(), b"\x01\x02\x04\x08")
  let bor = try! @cv.bitwise_or(c, d)
  assert_eq(try! bor.to_bytes(), b"\x03\x06\x0c\x18")
  let bxor = try! @cv.bitwise_xor(c, d)
  assert_eq(try! bxor.to_bytes(), b"\x02\x04\x08\x10")
  let bnot = try! @cv.bitwise_not(a)
  assert_eq(try! bnot.to_bytes(), b"\xfe\xfd\xfc\xfb")

  let cmp = try! @cv.compare(a, b, @cv.CMP_LT)
  assert_eq(try! cmp.to_bytes(), b"\xff\xff\x00\x00")

  let lower = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_8UC1,
    b"\x02\x02\x02\x02",
  )
  let upper = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_8UC1,
    b"\x03\x03\x03\x03",
  )
  let mask = try! @cv.in_range(a, lower, upper)
  assert_eq(try! mask.to_bytes(), b"\x00\xff\xff\x00")
  assert_eq(@cv.count_non_zero(a), 4)
  assert_eq(@cv.count_non_zero(mask), 2)
  let nz = try! @cv.find_non_zero(mask)
  assert_eq(nz.rows() * nz.cols(), 2)
}

///|
test "core ops: layout transforms and channels" {
  let a = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x03\x04")

  let flipped0 = try! @cv.flip(a, 0)
  assert_eq(try! flipped0.to_bytes(), b"\x03\x04\x01\x02")
  let flipped1 = try! @cv.flip(a, 1)
  assert_eq(try! flipped1.to_bytes(), b"\x02\x01\x04\x03")
  let transposed = try! @cv.transpose(a)
  assert_eq(try! transposed.to_bytes(), b"\x01\x03\x02\x04")
  let rotated = try! @cv.rotate(a, @cv.ROTATE_90_CLOCKWISE)
  assert_eq(try! rotated.to_bytes(), b"\x03\x01\x04\x02")

  let h = try! @cv.hconcat([a, a])
  assert_eq(h.rows(), 2)
  assert_eq(h.cols(), 4)
  let v = try! @cv.vconcat([a, a])
  assert_eq(v.rows(), 4)
  assert_eq(v.cols(), 2)
  let cat = try! @cv.concat([a, a], 1)
  assert_eq(cat.rows(), 2)
  assert_eq(cat.cols(), 4)

  let rep = try! @cv.repeat(a, 2, 3)
  assert_eq(rep.rows(), 4)
  assert_eq(rep.cols(), 6)
  let flat = try! @cv.reshape(a, [1, 4])
  assert_eq(flat.rows(), 1)
  assert_eq(flat.cols(), 4)
  assert_eq(try! flat.to_bytes(), b"\x01\x02\x03\x04")

  let rgb = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_8UC3,
    b"\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c",
  )
  let ch = try! @cv.extract_channel(rgb, 1)
  assert_eq(try! ch.to_bytes(), b"\x02\x05\x08\x0b")
}

///|
test "core ops: linear algebra, dft and norms" {
  let a = try! @cv.Mat::from_bytes(2, 2, @cv.CV_8UC1, b"\x01\x02\x03\x04")
  let norm = try! @cv.norm(a)
  assert_true(norm > 5.47 && norm < 5.48)
  assert_eq(@cv.get_optimal_dft_size(7), 8)
  assert_eq(@cv.border_interpolate(-1, 4, @cv.BORDER_REFLECT_101), 1)

  // 2x2 CV_32F [[1,2],[3,4]] -> determinant -2
  let fdata = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_32FC1,
    b"\x00\x00\x80\x3f\x00\x00\x00\x40\x00\x00\x40\x40\x00\x00\x80\x40",
  )
  let det = try! @cv.determinant(fdata)
  assert_true(det > -2.01 && det < -1.99)

  // magnitude/phase of (3, 4) -> 5 and ~53.13 degrees
  let x = try! @cv.Mat::from_bytes(
    1,
    1,
    @cv.CV_32FC1,
    b"\x00\x00\x40\x40",
  )
  let y = try! @cv.Mat::from_bytes(
    1,
    1,
    @cv.CV_32FC1,
    b"\x00\x00\x80\x40",
  )
  let mag = try! @cv.magnitude(x, y)
  let angle = try! @cv.phase(x, y, angle_in_degrees=true)
  assert_eq(try! mag.to_bytes(), b"\x00\x00\xa0\x40")
  let angle_bytes = try! angle.to_bytes()
  assert_eq(angle.rows(), 1)
  assert_eq(angle_bytes.length(), 4)
  let psnr_val = try! @cv.psnr(a, a)
  assert_true(psnr_val > 0.0)

  // DFT/IDFT and DCT/IDCT round-trip on tiny matrices
  let zeros = try! @cv.Mat::zeros(8, 8, @cv.CV_32FC1)
  let spectrum = try! @cv.dft(zeros)
  assert_eq(spectrum.rows(), 8)
  assert_eq(spectrum.cols(), 8)
  let back = try! @cv.idft(spectrum)
  assert_eq(back.rows(), 8)
  let dcted = try! @cv.dct(zeros)
  assert_eq(dcted.rows(), 8)
  let idcted = try! @cv.idct(dcted)
  assert_eq(idcted.rows(), 8)

  // Solve identity * b = b and gemm alpha * A * B + beta * C
  let eye = try! @cv.Mat::from_bytes(
    2,
    2,
    @cv.CV_32FC1,
    b"\x00\x00\x80\x3f\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x80\x3f",
  )
  let rhs = try! @cv.Mat::from_bytes(
    2,
    1,
    @cv.CV_32FC1,
    b"\x00\x00\x00\x40\x00\x00\x00\x41",
  )
  let (ok, solution) = try! @cv.solve(eye, rhs)
  assert_true(ok)
  assert_eq(try! solution.to_bytes(), try! rhs.to_bytes())
  let zero2 = try! @cv.Mat::zeros(2, 2, @cv.CV_32FC1)
  let gemmed = try! @cv.gemm(eye, fdata, 1.0, zero2, 0.0)
  assert_eq(try! gemmed.to_bytes(), try! fdata.to_bytes())

  // reduce / arg-reduce
  let row_sums = try! @cv.reduce(fdata, 0, @cv.REDUCE_SUM)
  assert_eq(row_sums.rows(), 1)
  assert_eq(row_sums.cols(), 2)
  let argmax = try! @cv.reduce_arg_max(fdata, 1)
  assert_eq(argmax.rows(), 2)
}
