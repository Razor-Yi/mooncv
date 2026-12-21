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

// ---------- VideoCapture 类（手写类协议示例） ----------

///|
extern "C" fn raw_video_capture_new() -> VideoCapture = "mbcv_mbt_videoio_capture_new"

///|
#borrow(cap, filename)
extern "C" fn raw_video_capture_open(cap : VideoCapture, filename : String) -> RawResult = "mbcv_mbt_videoio_capture_open"

///|
#borrow(cap)
extern "C" fn raw_video_capture_is_opened(cap : VideoCapture) -> RawResult = "mbcv_mbt_videoio_capture_is_opened"

///|
#borrow(cap)
extern "C" fn raw_video_capture_read(cap : VideoCapture) -> RawResult = "mbcv_mbt_videoio_capture_read"

///|
#borrow(cap)
extern "C" fn raw_video_capture_release(cap : VideoCapture) -> RawResult = "mbcv_mbt_videoio_capture_release"

// ---------- SIFT 工厂与 KeyPoint（手写类/工厂协议示例） ----------

///|
extern "C" fn raw_sift_create(nfeatures : Int, nOctaveLayers : Int, contrastThreshold : Double, edgeThreshold : Double, sigma : Double, enable_precise_upscale : Int) -> SIFT = "mbcv_mbt_features_sift_create"

///|
#borrow(sift, image, mask)
extern "C" fn raw_sift_detect_and_compute(sift : SIFT, image : Mat, mask : Mat) -> RawResult = "mbcv_mbt_features_sift_detect_and_compute"

///|
#borrow(sift, image)
extern "C" fn raw_sift_detect_and_compute_no_mask(sift : SIFT, image : Mat) -> RawResult = "mbcv_mbt_features_sift_detect_and_compute_no_mask"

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
