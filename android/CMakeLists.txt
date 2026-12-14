cmake_minimum_required(VERSION 3.18)
project(stockfish LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Full Stockfish 19 with its official network, embedded in the library, so
# Android grades with the same engine as desktop Stockfish 19 and Lichess.
# The sources in lite/ are the vendored Stockfish 19 tree; without
# USE_LITE_NET they build the full engine (bench 2497913, as upstream).
set(ENGINE_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/lite")
include("${CMAKE_CURRENT_SOURCE_DIR}/stockfish_net.cmake")

file(GLOB ENGINE_SOURCES
  "${ENGINE_ROOT}/src/*.cpp"
  "${ENGINE_ROOT}/src/nnue/*.cpp"
  "${ENGINE_ROOT}/src/nnue/features/*.cpp")
set_source_files_properties("${ENGINE_ROOT}/src/main.cpp" PROPERTIES COMPILE_DEFINITIONS "main=stockfish_engine_main")
add_library(stockfish SHARED ffi.cpp ${ENGINE_SOURCES}
  "${ENGINE_ROOT}/src/syzygy/tbprobe.cpp")
target_compile_definitions(stockfish PRIVATE USE_PTHREADS NDEBUG)
# Keep the engine itself optimized in Flutter debug builds too. Grading is
# based on fixed node counts, and matching native optimization avoids making
# development builds unnecessarily slow without changing the requested work.
target_compile_options(stockfish PRIVATE -fno-exceptions -O2)
target_link_options(stockfish PRIVATE -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384)
if(ANDROID_ABI STREQUAL "arm64-v8a")
  target_compile_definitions(stockfish PRIVATE IS_64BIT USE_POPCNT USE_NEON=8)
elseif(ANDROID_ABI STREQUAL "x86_64")
  target_compile_definitions(stockfish PRIVATE IS_64BIT)
endif()
