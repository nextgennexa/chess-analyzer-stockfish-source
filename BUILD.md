# Building the distributed Stockfish binaries

## Android (libstockfish.so) — VERIFIED (see CORRESPONDENCE.md)
Toolchain used for 1.0.8 (18 and 19): Android NDK 28.2.13676358, CMake 3.22.1 + Ninja (Android SDK), macOS host.
The Flutter/Android Gradle build invokes CMake on `android/CMakeLists.txt` with these settings (from the release
build's CMakeCache): build type RelWithDebInfo, `ANDROID_PLATFORM=android-21`, `CMAKE_CXX_FLAGS=-std=c++17`,
ABIs arm64-v8a, armeabi-v7a, x86_64; Android Gradle then strips debug info with `llvm-strip --strip-unneeded`.

Standalone equivalent (run from this package root):
```sh
NDK=$ANDROID_HOME/ndk/28.2.13676358
CM=$ANDROID_HOME/cmake/3.22.1/bin
for ABI in arm64-v8a armeabi-v7a x86_64; do
  $CM/cmake -S android -B build-$ABI -G Ninja -DCMAKE_MAKE_PROGRAM=$CM/ninja \
    -DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=$ABI -DANDROID_PLATFORM=android-21 -DANDROID_NDK=$NDK \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_FLAGS=-std=c++17
  $CM/ninja -C build-$ABI
  $NDK/toolchains/llvm/prebuilt/<host>/bin/llvm-strip --strip-unneeded \
    -o libstockfish-$ABI.so build-$ABI/libstockfish.so
done
```
CMake verifies the network checksum and stops if `lite/nn-61e7af4bb97d.nnue` does not match.
Result: identical to the distributed library except the 20-byte GNU build ID (derived from build paths).

### Using a modified engine
The Dart plugin loads `libstockfish.so` by name (`DynamicLibrary.open('libstockfish.so')`) and talks UCI through the
`stockfish_init` / `stockfish_main` / `stockfish_stdin_write` / `stockfish_stdout_read` functions in `ffi.cpp`. A rebuilt library with the
same exported functions can replace `lib/<abi>/libstockfish.so` inside an APK; the APK must then be re-aligned
(`zipalign`) and re-signed (`apksigner`) with your own key and installed as a separate installation (Android will
not update the Play-signed app with a differently signed APK).

## Android 1.0.8 (19) and later — standalone engine program (libstockfish_uci.so) — VERIFIED
Toolchain: Android NDK 28.2.13676358, CMake 3.22.1 + Ninja (Android SDK). From this package root:
```sh
sh android-uci/build.sh        # writes android-uci/out/<abi>/libstockfish_uci.so
```
Settings: Release, `ANDROID_PLATFORM=android-24`, static libc++, -O2, PIE, 16 KB page alignment, the same `lite/`
sources, defines and embedded network as the library build. Result: identical to the distributed files except the
GNU build ID (which depends on the build directory).

### Using a modified engine (19 and later)
The app runs `libstockfish_uci.so` from its native library directory with no arguments and speaks standard UCI on
stdin/stdout. Any UCI engine built as an Android executable can replace `lib/<abi>/libstockfish_uci.so` inside the
APK; the APK must then be re-aligned (`zipalign`) and re-signed (`apksigner`) with your own key and installed as a
separate installation.

## Android, full Stockfish 19 (package r4) — libstockfish_uci.so — VERIFIED (see CORRESPONDENCE.md)
Same toolchain and command as above, from this package root:
```sh
sh android-uci/build.sh        # writes android-uci/out/<abi>/libstockfish_uci.so
```
The build embeds `android/net/nn-1a298aa575a0.nnue` (included in the release zip; in a git checkout,
`android/stockfish_net.cmake` downloads it from tests.stockfishchess.org on the first build). CMake stops if its
SHA-256 differs. Compared with r3: no `USE_LITE_NET`, all `src/nnue/features/*.cpp` compiled, the official network.
Result: identical to the distributed files except the GNU build ID. "Using a modified engine" above applies as is.

## Android 1.0.21 (32) and later (package r5) — VERIFIED (see CORRESPONDENCE.md)
Same toolchain, and a 64-bit ARM build computer with its own `clang++` (macOS on Apple silicon was used), because the
build first runs a small program that writes the unpacked network. From this package root:
```sh
sh android-uci/build.sh                   # all ABIs, into android-uci/out/<abi>/
ABIS=arm64-v8a sh android-uci/build.sh    # one ABI
```
For arm64-v8a this makes three files that belong together:
- `libstockfish_net.so`: the network `nn-1a298aa575a0`, unpacked as the engine holds it in memory
  (`write_net_image.cpp`, `net_image.S`). `build.sh` checks the SHA-256 of the unpacked data.
- `libstockfish_uci_dotprod.so`: the engine for processors with the dot product instructions (Stockfish's
  `armv8-dotprod` settings), -O3 with link-time optimisation.
- `libstockfish_uci.so`: the program the app starts. The same engine without those instructions; it hands over to the
  file above where the processor has them.
armeabi-v7a and x86_64 are built with the r4 settings. All variants give the same search results:
`bench 16 1 14` reports 3932625 nodes with both ARM engines and with the r4 engine.

"Using a modified engine" above applies: replace `libstockfish_uci.so` with any UCI engine built as an Android
executable. A complete modified build replaces all three arm64-v8a files.

## Web (stockfish-19-lite-single.js / .wasm) — NOT REPRODUCED LOCALLY
The distributed files are the upstream author's release files (byte-identical to npm `stockfish@19.0.0`).
Upstream build instructions (README of stockfish.js v19.0.0): install emscripten 3.1.7, then from the extracted
`upstream/stockfish.js-19.0.0.tar.gz` run `./build.js` (see `./build.js --help`; `--all` builds every flavour,
including lite single-threaded). Reproducing the exact .wasm also depends on the upstream build environment;
this has not been re-verified here (emscripten is not installed on the build machine).

## How the apps run the engine
- Android 18: the app's Dart code uses the `stockfish` plugin (dart-plugin/), which loads libstockfish.so in the app
  process and exchanges UCI text lines with it.
- Android 19 and later: the app starts `libstockfish_uci.so` as a separate process and exchanges UCI text lines
  over its standard input and output.
- Android with full Stockfish 19 (package r4): the same, with the full engine program.
- Web: the app starts `stockfish/stockfish-19-lite-single.js` as a Web Worker (`new Worker(...)`) and exchanges UCI
  text lines with `postMessage` / `onmessage`. The worker script loads the .wasm from the same directory.
- Web builds that include the full engine (package r4) start `stockfish/stockfish-19-single.js` the same way for
  analysis once its 99 MB .wasm is downloaded (unmodified npm `stockfish@19.0.0` files; see `NOTICE.md`); the Lite
  files above stay in use until then and for the computer opponent.
