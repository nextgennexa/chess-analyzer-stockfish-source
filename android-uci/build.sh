#!/bin/sh
# Builds the separate-process Stockfish for each ABI into
# android-uci/out/<abi>/ (the app ships them in lib/<abi>/). 64-bit ARM gets
# two engines that share one network file (see CMakeLists.txt); the others get
# a single executable with the network inside. Needs a 64-bit ARM build
# computer (Apple silicon): it writes the network the way ARM phones hold it.
set -eu
cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
NDK="${ANDROID_NDK:-$SDK/ndk/28.2.13676358}"
CMAKE="$SDK/cmake/3.22.1/bin/cmake"
NINJA="$SDK/cmake/3.22.1/bin/ninja"
OUT=out
TOOLS="$NDK/toolchains/llvm/prebuilt/$(uname -s | tr A-Z a-z)-x86_64/bin"

# The unpacked network, written by the engine's own loader.
IMG="$PWD/build/net_image"
SRC="$PWD/../android/lite/src"
write_image() { # name, extra compiler flags
  NAME=$1
  shift
  HERE=$PWD
  cd "$IMG" # incbin finds the network here
  clang++ -std=c++17 -O2 -DUSE_PTHREADS -DNDEBUG -DIS_64BIT -DUSE_POPCNT \
    -DUSE_NEON=8 -DNEXA_WRITE_NET_IMAGE "$@" -I"$SRC" \
    "$HERE/write_net_image.cpp" $(ls "$SRC"/*.cpp | grep -v '/main.cpp$') \
    "$SRC"/nnue/*.cpp "$SRC"/nnue/features/*.cpp "$SRC"/syzygy/tbprobe.cpp \
    -o "write_$NAME"
  "./write_$NAME" "$NAME.bin" "${NAME}_layers.bin"
  cd "$HERE"
}
arm64_image() {
  mkdir -p "$IMG"
  # Downloads the pinned network if it is missing.
  NET="$PWD/../android/stockfish_net.cmake"
  (cd "$IMG" && "$CMAKE" -P "$NET")
  write_image dotprod -march=armv8.2-a+dotprod -DUSE_NEON_DOTPROD
  write_image plain
  mv "$IMG/dotprod.bin" "$IMG/net_image.bin"
  mv "$IMG/plain_layers.bin" "$IMG/net_plain_layers.bin"
  rm "$IMG/plain.bin" "$IMG/dotprod_layers.bin"
  # Same network as always, only unpacked. Changes only with the network or
  # Stockfish's memory layout: then compare results before updating these.
  (cd "$IMG" && shasum -a 256 -c - <<SUMS
c4d28274a52b96edbda730238e6a51d20c94c094e846b86bf70aac0ff617933d  net_image.bin
a8df2f4894e804b072341706653c9dd349127ec3b26bee6ea000677fe00888c8  net_plain_layers.bin
SUMS
  )
}

for ABI in ${ABIS:-arm64-v8a armeabi-v7a x86_64}; do
  [ "$ABI" != arm64-v8a ] || arm64_image
  B="build/$ABI"
  "$CMAKE" -S . -B "$B" -G Ninja -DCMAKE_MAKE_PROGRAM="$NINJA" \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$ABI" -DANDROID_PLATFORM=android-24 \
    -DANDROID_STL=c++_static -DCMAKE_BUILD_TYPE=Release \
    -DNET_IMAGE_DIR="$IMG" --no-warn-unused-cli >/dev/null
  # Run from the build dir so incbin finds the copied network file.
  (cd "$B" && "$NINJA" >ninja.log) || { tail -n 30 "$B/ninja.log"; exit 1; }
  mkdir -p "$OUT/$ABI"
  for FILE in "$B"/libstockfish_*.so; do
    LIB="$OUT/$ABI/$(basename "$FILE")"
    "$TOOLS/llvm-strip" -o "$LIB" "$FILE"
    echo "$ABI $(basename "$FILE"): $(wc -c < "$LIB") bytes"
  done
done
