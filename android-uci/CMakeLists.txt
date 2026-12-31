# Builds full Stockfish 19 (official network nn-1a298aa575a0) as a standalone
# Android executable that the app launches as a separate process and talks to
# over UCI (stdin/stdout), from android/lite/src. Package r5: 64-bit ARM gets
# two engines that share one network file; the other ABIs are as in r4.
#
# The outputs are named lib*.so so Android packages them under lib/<abi>/ and
# installs them into the app's read-only nativeLibraryDir, the only app
# location from which execution is permitted on Android 10+.
cmake_minimum_required(VERSION 3.18)
project(stockfish_uci LANGUAGES CXX ASM)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

get_filename_component(ENGINE_ROOT
  "${CMAKE_CURRENT_SOURCE_DIR}/../android/lite" ABSOLUTE)
include("${ENGINE_ROOT}/../stockfish_net.cmake")
file(GLOB ENGINE_SOURCES
  "${ENGINE_ROOT}/src/*.cpp"
  "${ENGINE_ROOT}/src/nnue/*.cpp"
  "${ENGINE_ROOT}/src/nnue/features/*.cpp")
list(APPEND ENGINE_SOURCES "${ENGINE_ROOT}/src/syzygy/tbprobe.cpp")

function(add_engine target output)
  add_executable(${target} ${ENGINE_SOURCES})
  set_target_properties(${target} PROPERTIES OUTPUT_NAME "${output}")
  target_compile_definitions(${target} PRIVATE USE_PTHREADS NDEBUG)
  target_compile_options(${target} PRIVATE -fno-exceptions)
  target_link_options(${target} PRIVATE -pie
    -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384)
endfunction()

add_engine(stockfish_uci "libstockfish_uci.so")
if(ANDROID_ABI STREQUAL "arm64-v8a")
  # Two small engines and one network file (build.sh writes NET_IMAGE_DIR):
  # libstockfish_uci.so runs on every phone and hands over to
  # libstockfish_uci_dotprod.so where the processor has the dot product
  # instructions (Stockfish's own armv8-dotprod build: same results, faster).
  # Both map libstockfish_net.so, so all engine processes share one network.
  add_library(stockfish_net SHARED net_image.S)
  target_include_directories(stockfish_net PRIVATE "${NET_IMAGE_DIR}")
  set_property(SOURCE net_image.S APPEND PROPERTY OBJECT_DEPENDS
    "${NET_IMAGE_DIR}/net_image.bin;${NET_IMAGE_DIR}/net_plain_layers.bin")
  target_link_options(stockfish_net PRIVATE -nostdlib
    -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384)
  set_target_properties(stockfish_net PROPERTIES LINKER_LANGUAGE CXX)
  add_engine(stockfish_uci_dotprod "libstockfish_uci_dotprod.so")
  # In a file, because CMake and ninja garble the dollar sign.
  file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/rpath.rsp" "-Wl,-rpath,\$ORIGIN\n")
  foreach(target stockfish_uci stockfish_uci_dotprod)
    target_compile_definitions(${target} PRIVATE
      IS_64BIT USE_POPCNT USE_NEON=8 NEXA_NET_IMAGE)
    # The network must stay in its own file: no copy into the engine.
    target_compile_options(${target} PRIVATE -O3 -flto=full
      -fno-direct-access-external-data)
    target_link_options(${target} PRIVATE -O3 -flto=full
      -Wl,-z,nocopyreloc "@${CMAKE_CURRENT_BINARY_DIR}/rpath.rsp" -Wl,--enable-new-dtags)
    target_link_libraries(${target} PRIVATE stockfish_net)
    set_target_properties(${target} PROPERTIES SKIP_BUILD_RPATH ON)
  endforeach()
  target_compile_definitions(stockfish_uci PRIVATE
    NEXA_DOTPROD_ENGINE="libstockfish_uci_dotprod.so")
  target_compile_definitions(stockfish_uci_dotprod PRIVATE USE_NEON_DOTPROD)
  target_compile_options(stockfish_uci_dotprod PRIVATE -march=armv8.2-a+dotprod)
  target_link_options(stockfish_uci_dotprod PRIVATE -march=armv8.2-a+dotprod)
else()
  target_compile_options(stockfish_uci PRIVATE -O2)
  if(ANDROID_ABI STREQUAL "x86_64")
    target_compile_definitions(stockfish_uci PRIVATE IS_64BIT)
  endif()
endif()
