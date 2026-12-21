[CmdletBinding()]
param(
  [string]$OpenCV_DIR = $env:OPENCV_DIR,
  [string]$MoonbitIncludeDir = $env:MOONBIT_INCLUDE_DIR,
  [ValidateSet("Release", "Debug")][string]$Config = "Release",
  [switch]$SkipMbt,
  [switch]$SkipTests,
  [switch]$SkipCodegen
)

# NOTE: keep this file ASCII-only: Windows PowerShell 5.1 reads BOM-less scripts as ANSI.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

# 1. Locate OpenCV 5 (default C:\opencv\build)
if (-not $OpenCV_DIR) {
  foreach ($cand in @("C:\opencv\build", (Join-Path $root "third_party\opencv\build"))) {
    if (Test-Path (Join-Path $cand "OpenCVConfig.cmake")) { $OpenCV_DIR = $cand; break }
  }
}
if (-not $OpenCV_DIR -or -not (Test-Path (Join-Path $OpenCV_DIR "OpenCVConfig.cmake"))) {
  throw "OpenCV 5 not found: pass -OpenCV_DIR pointing to the dir containing OpenCVConfig.cmake (e.g. C:\opencv\build)"
}

# 2. Locate moonbit.h (default %USERPROFILE%\.moon\include)
if (-not $MoonbitIncludeDir -and (Test-Path (Join-Path $env:USERPROFILE ".moon\include\moonbit.h"))) {
  $MoonbitIncludeDir = Join-Path $env:USERPROFILE ".moon\include"
}
if (-not $SkipMbt -and (-not $MoonbitIncludeDir -or -not (Test-Path (Join-Path $MoonbitIncludeDir "moonbit.h")))) {
  throw "moonbit.h not found: set MOONBIT_INCLUDE_DIR or pass -SkipMbt to build only the pure C shim"
}

# 3. Locate cmake (PATH or CMake bundled with Visual Studio)
$cmake = (Get-Command cmake -ErrorAction SilentlyContinue).Source
if (-not $cmake) {
  $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
  if (Test-Path $vswhere) {
    $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ($vsPath) {
      $cand = Join-Path $vsPath "Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
      if (Test-Path $cand) { $cmake = $cand }
    }
  }
}
if (-not $cmake) { throw "cmake not found: install CMake or the Visual Studio C++ CMake tools component" }

# 3.5 Regenerate bindings with uv (codegen/generate.py) unless -SkipCodegen
if (-not $SkipCodegen) {
  $uv = (Get-Command uv -ErrorAction SilentlyContinue).Source
  if (-not $uv) {
    $uvCand = Join-Path $env:USERPROFILE ".local\bin\uv.exe"
    if (Test-Path $uvCand) { $uv = $uvCand }
  }
  if (-not $uv) { throw "uv not found: install uv or pass -SkipCodegen to reuse existing codegen output" }
  $opencvSources = Join-Path (Split-Path -Parent $OpenCV_DIR) "sources"
  if (-not (Test-Path (Join-Path $opencvSources "modules\python\src2\hdr_parser.py"))) {
    throw "OpenCV sources not found at $opencvSources (expected modules\python\src2\hdr_parser.py); pass -SkipCodegen to reuse existing codegen output"
  }
  Push-Location $root
  try {
    & $uv run python codegen/generate.py --opencv $opencvSources --project $root
    if ($LASTEXITCODE -ne 0) { throw "codegen failed" }
  } finally {
    Pop-Location
  }
}

$shimDir = Join-Path $root "shim"
$buildDir = Join-Path $root "build\shim"

$cmakeArgs = @(
  "-S", $shimDir,
  "-B", $buildDir,
  "-G", "Visual Studio 17 2022",
  "-A", "x64",
  "-DOpenCV_DIR=$OpenCV_DIR"
)
if ($SkipMbt) {
  $cmakeArgs += "-DMBCV_BUILD_MBT=OFF"
} else {
  $cmakeArgs += "-DMOONBIT_INCLUDE_DIR=$MoonbitIncludeDir"
}

& $cmake @cmakeArgs
if ($LASTEXITCODE -ne 0) { throw "cmake configure failed" }
& $cmake --build $buildDir --config $Config
if ($LASTEXITCODE -ne 0) { throw "cmake build failed" }

$opencvBin = Join-Path $OpenCV_DIR "x64\vc16\bin"
$opencvLibDir = Join-Path $OpenCV_DIR "x64\vc16\lib"
$smoke = Join-Path $buildDir "$Config\mbcv_smoke.exe"

Write-Host ""
Write-Host "Build done: $buildDir\$Config"
if (Test-Path $smoke) {
  $oldPath = $env:PATH
  $env:PATH = "$opencvBin;$oldPath"
  try {
    & $smoke
    if ($LASTEXITCODE -ne 0) { throw "mbcv_smoke failed" }
  } finally {
    $env:PATH = $oldPath
  }
}

if ($SkipMbt) {
  Write-Host "Skipped MoonBit part (-SkipMbt)"
  return
}

# 4. Regenerate native link flags in cv/moon.pkg so moon test links the current libs
$libDir = Join-Path $buildDir $Config
$mbtLib = (Join-Path $libDir "mbcv_mbt.lib") -replace '\\', '/'
$cvLib = (Join-Path $libDir "mbcv.lib") -replace '\\', '/'
$world = Get-ChildItem $opencvLibDir -Filter "opencv_world*.lib" -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -notmatch 'd\.lib$' } | Select-Object -First 1
if (-not $world) {
  throw "opencv_world*.lib not found under $opencvLibDir (expecting the OpenCV 5 prebuilt world package)"
}
$linkFlags = "$mbtLib $cvLib $(($world.FullName -replace '\\', '/'))"
$pkg = @"
pkgtype(kind: "library")

options(
  link: {
    "native": {
      "cc-link-flags": "$linkFlags",
    },
  },
)
"@
$pkgPath = Join-Path $root "cv\moon.pkg"
[System.IO.File]::WriteAllText($pkgPath, $pkg, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Wrote $pkgPath"

if (-not $SkipTests) {
  $oldPath = $env:PATH
  $env:PATH = "$opencvBin;$(Join-Path $env:USERPROFILE '.moon\bin');$oldPath"
  Push-Location $root
  try {
    & moon test --target native
    if ($LASTEXITCODE -ne 0) { throw "moon test --target native failed" }
  } finally {
    Pop-Location
    $env:PATH = $oldPath
  }
}
