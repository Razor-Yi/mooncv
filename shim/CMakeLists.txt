cmake_minimum_required(VERSION 3.20)
project(mbcv LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

if(MSVC)
  add_compile_options(/utf-8)
  # 与 MoonBit native 运行时保持一致：静态 CRT（/MT），否则链接期会出现 __imp_* 未解析
  set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif()

option(MBCV_BUILD_MBT "Build MoonBit support/adapter library" ON)

find_package(OpenCV 5 REQUIRED COMPONENTS core imgcodecs)

# Generated sources are globbed so adding a new module in codegen/allowlist.toml
# only requires re-running the generator + cmake configure.
file(GLOB MBCV_GENERATED_SHIM_SOURCES CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/src/generated_*.cpp"
)

add_library(mbcv STATIC
  include/mbcv.h
  include/mbcv_mbt_support.h
  include/mbcv_mbt.h
  src/mbcv_internal.hpp
  src/core.cpp
  src/imgcodecs.cpp
  src/videoio.cpp
  src/features.cpp
  ${MBCV_GENERATED_SHIM_SOURCES}
)
target_include_directories(mbcv PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(mbcv PUBLIC ${OpenCV_LIBS})

# 纯 C ABI 冒烟测试（不依赖 MoonBit 运行时）
add_executable(mbcv_smoke tests/smoke.c)
target_link_libraries(mbcv_smoke PRIVATE mbcv)

if(MBCV_BUILD_MBT)
  find_path(MOONBIT_INCLUDE_DIR moonbit.h REQUIRED)
  message(STATUS "MoonBit include dir: ${MOONBIT_INCLUDE_DIR}")

  file(GLOB MBCV_GENERATED_MBT_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/generated_mbt_*.c"
  )

  add_library(mbcv_mbt STATIC
    src/mbt_support.c
    src/mbt_core.c
    src/mbt_videoio.c
    src/mbt_features.c
    ${MBCV_GENERATED_MBT_SOURCES}
  )
  target_include_directories(mbcv_mbt PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${MOONBIT_INCLUDE_DIR}
  )
  target_link_libraries(mbcv_mbt PUBLIC mbcv)
endif()
