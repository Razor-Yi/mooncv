///|
#borrow(path, data)
extern "C" fn write_text_file_raw(
  path : Bytes,
  path_len : Int,
  data : Bytes,
  data_len : Int,
) -> Unit = "cylinder_write_text_file"

///|
fn write_text_file(path : String, content : String) -> Unit {
  let p = @utf8.encode(path)
  let d = @utf8.encode(content)
  write_text_file_raw(p, p.length(), d, d.length())
}

///|
fn run_detect(
  input_path : String,
  csv_path : String,
  overlay_path : String,
  contact_path : String,
) -> String raise @cv.CvError {
  let img = @cv.imread(input_path, flags=@cv.IMREAD_GRAYSCALE)
  let orig_w = img.cols()
  let orig_h = img.rows()
  let circles = detect_white_edges(img)

  let mut csv = "index,center_x,center_y,radius_px\n"
  let mut table = "  #       cx        cy   radius\n"
  for i = 0; i < circles.length(); i = i + 1 {
    let c = circles[i]
    let cx = (c.x + 0.5).to_int()
    let cy = (c.y + 0.5).to_int()
    let r = (c.r + 0.5).to_int()
    csv = csv + "\{(i + 1)},\{cx},\{cy},\{r}\n"
    let id = if i + 1 < 10 { "  " } else { " " }
    table = table +
      "\{id}\{(i + 1)}  \{cx}  \{cy}  \{r}\n"
  }
  write_text_file(csv_path, csv)

  let overlay = make_overlay(img, circles)
  @cv.imwrite(overlay_path, overlay)
  let sheet = make_contact_sheet(img, circles)
  @cv.imwrite(contact_path, sheet)

  let report = "image: \{orig_w} x \{orig_h} (W x H)\n" +
    "detected white-end-face circles: \{circles.length()}\n" +
    table +
    "csv: \{csv_path}\n" +
    "overlay: \{overlay_path}\n" +
    "contact sheet: \{contact_path}\n"
  report
}

///|
fn main {
  let args = @env.args()
  let input_path = if args.length() > 1 {
    args[1]
  } else {
    "E:/巴荒/sige/1_1_2026-12-14-19-39-58-8629.tif"
  }
  let csv_path = if args.length() > 2 { args[2] } else { "cylinder_edges.csv" }
  let overlay_path = if args.length() > 3 {
    args[3]
  } else {
    "cylinder_white_edges.png"
  }
  let contact_path = if args.length() > 4 {
    args[4]
  } else {
    "cylinder_white_edges_contact.png"
  }
  let result = try {
    Some(run_detect(input_path, csv_path, overlay_path, contact_path))
  } catch {
    @cv.CvError(code, msg, func) => {
      println("OpenCV error \{code}: \{msg} (\{func})")
      None
    }
  }
  match result {
    Some(report) => println(report)
    None => @env.exit(1)
  }
}
