# Builds full Stockfish 19 (official network nn-1a298aa575a0, embedded) as a
# standalone Android executable that Chess Analyzer launches as a separate
# process and talks to over UCI (stdin/stdout). Package r4: same sources as
# r3 (android/lite/src), built WITHOUT USE_LITE_NET, all NNUE feature files
# compiled, network from android/stockfish_net.cmake. r3 built Stockfish 19
# Lite from the same sources.
#
# The output is named libstockfish_uci.so so Android packages it under
# lib/<abi>/ and installs it into the app's read-only nativeLibraryDir, the
# only app location from which execution is permitted on Android 10+.

cmake_minimum_required(VERSION 3.18)
project(stockfish_uci LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

get_filename_component(ENGINE_ROOT
  "${CMAKE_CURRENT_SOURCE_DIR}/../android/lite" ABSOLUTE)
include("${CMAKE_CURRENT_SOURCE_DIR}/../android/stockfish_net.cmake")
file(GLOB ENGINE_SOURCES
  "${ENGINE_ROOT}/src/*.cpp"
  "${ENGINE_ROOT}/src/nnue/*.cpp"
  "${ENGINE_ROOT}/src/nnue/features/*.cpp")
add_executable(stockfish_uci ${ENGINE_SOURCES}
  "${ENGINE_ROOT}/src/syzygy/tbprobe.cpp")
set_target_properties(stockfish_uci PROPERTIES OUTPUT_NAME "libstockfish_uci.so")
target_compile_definitions(stockfish_uci PRIVATE USE_PTHREADS NDEBUG)
target_compile_options(stockfish_uci PRIVATE -fno-exceptions -O2)
target_link_options(stockfish_uci PRIVATE -pie
  -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384)
if(ANDROID_ABI STREQUAL "arm64-v8a")
  target_compile_definitions(stockfish_uci PRIVATE IS_64BIT USE_POPCNT USE_NEON=8)
elseif(ANDROID_ABI STREQUAL "x86_64")
  target_compile_definitions(stockfish_uci PRIVATE IS_64BIT)
endif()
