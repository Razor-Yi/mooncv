///|
/// 原始 FFI 声明，只在 ffi.mbt / mat.mbt / imgcodecs.mbt 内部使用；业务代码不要直接调用。
/// 所有指针/GC 参数都标 `#borrow`（C 侧只借用，不 decref）；返回值所有权交给 MoonBit。
/// 所有 C 符号都由 shim 的 mbcv_mbt_* 提供。

// ---------- Mat 适配器 ----------

///|
extern "C" fn raw_mat_new(rows : Int, cols : Int, typ : Int) -> RawResult = "mbcv_mbt_core_mat_new"

///|
extern "C" fn raw_mat_zeros(rows : Int, cols : Int, typ : Int) -> RawResult = "mbcv_mbt_core_mat_zeros"

///|
#borrow(data)
extern "C" fn raw_mat_from_bytes(rows : Int, cols : Int, typ : Int, data : Bytes, len : Int) -> RawResult = "mbcv_mbt_core_mat_from_bytes"

///|
#borrow(data)
extern "C" fn raw_mat_from_bytes_view(rows : Int, cols : Int, typ : Int, data : Bytes, len : Int) -> RawResult = "mbcv_mbt_core_mat_from_bytes_view"

///|
#borrow(m)
extern "C" fn raw_mat_to_bytes(m : Mat) -> RawResult = "mbcv_mbt_core_mat_to_bytes"

///|
#borrow(m)
extern "C" fn raw_mat_clone(m : Mat) -> RawResult = "mbcv_mbt_core_mat_clone"

///|
#borrow(m)
extern "C" fn raw_mat_roi(m : Mat, x : Int, y : Int, width : Int, height : Int) -> RawResult = "mbcv_mbt_core_mat_roi"

///|
#borrow(m)
extern "C" fn raw_mat_rows(m : Mat) -> Int = "mbcv_mbt_mat_rows"

///|
#borrow(m)
extern "C" fn raw_mat_cols(m : Mat) -> Int = "mbcv_mbt_mat_cols"

///|
#borrow(m)
extern "C" fn raw_mat_channels(m : Mat) -> Int = "mbcv_mbt_mat_channels"

///|
#borrow(m)
extern "C" fn raw_mat_type(m : Mat) -> Int = "mbcv_mbt_mat_type"

///|
#borrow(m)
extern "C" fn raw_mat_byte_len(m : Mat) -> Int64 = "mbcv_mbt_mat_byte_len"

///|
#borrow(m)
extern "C" fn raw_mat_is_empty(m : Mat) -> Int = "mbcv_mbt_mat_is_empty"

///|
#borrow(m)
extern "C" fn raw_mat_release(m : Mat) -> Unit = "mbcv_mbt_mat_release"

///|
extern "C" fn raw_mat_empty() -> Mat = "mbcv_mbt_mat_empty"

// ---------- RawResult 访问器 ----------

///|
#borrow(res)
extern "C" fn raw_result_status(res : RawResult) -> Int = "mbcv_mbt_result_status"

///|
#borrow(res)
extern "C" fn raw_result_err_code(res : RawResult) -> Int = "mbcv_mbt_result_err_code"

///|
#borrow(res)
extern "C" fn raw_result_err_message(res : RawResult) -> String = "mbcv_mbt_result_err_message"

///|
#borrow(res)
extern "C" fn raw_result_err_func(res : RawResult) -> String = "mbcv_mbt_result_err_func"

///|
#borrow(res)
extern "C" fn raw_result_kind(res : RawResult, slot : Int) -> Int = "mbcv_mbt_result_kind"

///|
#borrow(res)
extern "C" fn raw_result_take_mat(res : RawResult, slot : Int) -> Mat = "mbcv_mbt_result_take_mat"

///|
#borrow(res)
extern "C" fn raw_result_take_bytes(res : RawResult, slot : Int) -> Bytes = "mbcv_mbt_result_take_bytes"

///|
#borrow(res)
extern "C" fn raw_result_take_f64(res : RawResult, slot : Int) -> Double = "mbcv_mbt_result_take_f64"

///|
#borrow(res)
extern "C" fn raw_result_take_i64(res : RawResult, slot : Int) -> Int64 = "mbcv_mbt_result_take_i64"

///|
#borrow(res)
extern "C" fn raw_result_f64_array_at(res : RawResult, slot : Int, index : Int) -> Double = "mbcv_mbt_result_f64_array_at"

///|
#borrow(res)
extern "C" fn raw_result_len(res : RawResult, slot : Int) -> Int = "mbcv_mbt_result_len"

///|
#borrow(res)
extern "C" fn raw_result_array_take(res : RawResult, slot : Int, index : Int) -> Mat = "mbcv_mbt_result_array_take"

///|
#borrow(res)
extern "C" fn raw_result_point_field(res : RawResult, slot : Int, index : Int, field : Int) -> Int = "mbcv_mbt_result_point_field"

///|
#borrow(res)
extern "C" fn raw_result_contour_len(res : RawResult, slot : Int, contour : Int) -> Int = "mbcv_mbt_result_contour_len"

///|
#borrow(res)
extern "C" fn raw_result_contour_point_field(res : RawResult, slot : Int, contour : Int, index : Int, field : Int) -> Int = "mbcv_mbt_result_contour_point_field"

///|
#borrow(res)
extern "C" fn raw_result_delete(res : RawResult) -> Unit = "mbcv_mbt_result_delete"

// ---------- 输入容器列表（Array[Mat] / Array[Int] -> C++ 容器句柄） ----------

///|
extern "C" fn raw_mat_list_new() -> MatList = "mbcv_mbt_mat_list_new"

///|
#borrow(list, m)
extern "C" fn raw_mat_list_push(list : MatList, m : Mat) -> Unit = "mbcv_mbt_mat_list_push"

///|
#borrow(list)
extern "C" fn raw_mat_list_delete(list : MatList) -> Unit = "mbcv_mbt_mat_list_delete"

///|
extern "C" fn raw_int_list_new() -> IntList = "mbcv_mbt_int_list_new"

///|
#borrow(list)
extern "C" fn raw_int_list_push(list : IntList, value : Int) -> Unit = "mbcv_mbt_int_list_push"

///|
#borrow(list)
extern "C" fn raw_int_list_delete(list : IntList) -> Unit = "mbcv_mbt_int_list_delete"

///|
#borrow(res)
extern "C" fn raw_result_keypoint_field(res : RawResult, slot : Int, index : Int, field : Int) -> Double = "mbcv_mbt_result_keypoint_field"

///|
extern "C" fn raw_float_list_new() -> FloatList = "mbcv_mbt_float_list_new"

///|
#borrow(list)
extern "C" fn raw_float_list_push(list : FloatList, value : Float) -> Unit = "mbcv_mbt_float_list_push"

///|
#borrow(list)
extern "C" fn raw_float_list_delete(list : FloatList) -> Unit = "mbcv_mbt_float_list_delete"

///|
#borrow(res)
extern "C" fn raw_result_take_string(res : RawResult, slot : Int) -> String = "mbcv_mbt_result_take_string"

///|
extern "C" fn raw_keypoint_list_new() -> KeyPointList = "mbcv_mbt_keypoint_list_new"

///|
#borrow(list)
extern "C" fn raw_keypoint_list_push(list : KeyPointList, x : Double, y : Double, size : Double, angle : Double, response : Double, octave : Int, class_id : Int) -> Unit = "mbcv_mbt_keypoint_list_push"

///|
#borrow(list)
extern "C" fn raw_keypoint_list_delete(list : KeyPointList) -> Unit = "mbcv_mbt_keypoint_list_delete"

///|
extern "C" fn raw_point_list_new() -> PointList = "mbcv_mbt_point_list_new"

///|
#borrow(list)
extern "C" fn raw_point_list_push(list : PointList, x : Int, y : Int) -> Unit = "mbcv_mbt_point_list_push"

///|
#borrow(list)
extern "C" fn raw_point_list_delete(list : PointList) -> Unit = "mbcv_mbt_point_list_delete"

///|
extern "C" fn raw_contours_list_new() -> ContoursList = "mbcv_mbt_contours_list_new"

///|
#borrow(list)
extern "C" fn raw_contours_list_begin(list : ContoursList) -> Unit = "mbcv_mbt_contours_list_begin"

///|
#borrow(list)
extern "C" fn raw_contours_list_push_point(list : ContoursList, x : Int, y : Int) -> Unit = "mbcv_mbt_contours_list_push_point"

///|
#borrow(list)
extern "C" fn raw_contours_list_delete(list : ContoursList) -> Unit = "mbcv_mbt_contours_list_delete"
