# cylinder_finder — MoonBit 圆柱端面白色圆边定位

使用仓库内 `@cv`（OpenCV 5.1 MoonBit native 封装）读取大幅 TIFF，定位每个工位金属座中**暗环内部白色圆盘的外圆边**（圆心 + 半径），并输出坐标表与标注图。

## 目标特征

- 输入示例：`E:\巴荒\sige\1_1_2026-12-14-19-39-58-8629.tif`（`42000 x 8192` 灰度）
- 画面为 13 个工位纵向排列；每个工位右侧金属座中心有一个圆柱端面：
  - 最内侧是带十字标记的亮白圆盘（目标）
  - 白盘外是深色环，再外面是亮金属环/外圈导引圆
- 本程序检测的是白盘外缘（原图半径约 160–170 px），不是外圈导引圆（约 430 px）。

## 检测流程

1. 原图缩放至 `1024 x 5250`（`INTER_AREA`），`3x3` 高斯模糊。
2. `hough_circles`（`HOUGH_GRADIENT`，`dp=1.2`，`min_dist=150`，`min_radius=16`，`max_radius=23`，`param2=28`）寻找 1/8 缩放下的白盘圆边。
3. 解析 `HoughCircles` 返回的 `CV_32FC3` Mat（每项 `x,y,r`），按 x 方向聚类（容差 25 px），取最密集的工位列并按 y 排序。
4. 对每个候选在原图裁 `480 x 480` ROI，全分辨率再跑 `hough_circles`（`min_radius=150`，`max_radius=178`，`param2=40`）精修圆心和半径。
5. 输出：
   - `cylinder_edges.csv`：`index,center_x,center_y,radius_px`（原图像素坐标）
   - `cylinder_white_edges.png`：整图缩放标注（绿色圆圈 + 编号）
   - `cylinder_white_edges_contact.png`：13 个圆柱端面 4x4 放大拼接检查图

## 运行

先确保已构建 OpenCV shim（仓库根目录 `scripts\build_native.cmd -SkipCodegen` 或已有 `build/shim/Release/*.lib`），然后：

```powershell
cd E:\Study\cv2
$env:PATH = "C:\opencv\build\x64\vc16\bin;C:\Users\Razor\.moon\bin;$env:PATH"
moon run examples/cylinder_finder --target native -- `
  "E:\巴荒\sige\1_1_2026-12-14-19-39-58-8629.tif" `
  examples\cylinder_finder\result\cylinder_edges.csv `
  examples\cylinder_finder\result\cylinder_white_edges.png `
  examples\cylinder_finder\result\cylinder_white_edges_contact.png
```

不传参数时使用默认输入路径，并在当前目录生成同名输出文件。
