# Origin and modification notices

## Stockfish engine source (android/lite/src, 50 files)
- Origin: https://github.com/nmrugg/stockfish.js tag v19.0.0 — `src/` directory. Stockfish.js 19 is based on
  Stockfish (official-stockfish/Stockfish) by T. Romstad, M. Costalba, J. Kiiski, G. Linscott and the
  contributors listed in `AUTHORS`; the JS/WASM port is (c) Chess.com, LLC / Nathan Rugg. Licence: GPL-3.0.
- Upstream archive SHA-256: 183b576fa9c8610a9be48c6e5b97506502985e64a771e769a16dbecf2f125d54 (copy in `upstream/`).
- MODIFIED by Chess Analyzer (2026-10-17): `src/main.cpp` — one line, `uci.loop();` → `uci->loop();`
  (the native build holds the UCI engine in a std::unique_ptr). See `patches/main.cpp.patch`.
  The other 49 source files are byte-identical to upstream up to package r4; package r5 changes five of them (see
  the end of this file).

## NNUE network (android/lite/nn-61e7af4bb97d.nnue)
- Name nn-61e7af4bb97d, SHA-256 61e7af4bb97d51eeeb25d322916f86513b5cd3a827ce189c98c6e31946f99e5b, 1,166,381 bytes.
- Source: https://tests.stockfishchess.org/api/nn/nn-61e7af4bb97d.nnue — Stockfish 19 "lite" network credited by the
  upstream README to sscg13 (https://github.com/sscg13/Stockfish/tree/sf19-1mb). Unmodified. Embedded in the binary at
  build time (`USE_LITE_NET`). Licence: CC0 1.0 — see `CORRESPONDENCE.md` § Network licence.

## Flutter plugin `stockfish` 1.8.1 (Arjan Aswal, GPL-3.0)
- Origin: https://pub.dev/packages/stockfish version 1.8.1 (archive SHA-256
  b27956fa6c21f8637db62411c564d1ba1d0b0e9e27ee928f42a85367da891fa0, copy in `upstream/`).
- Unmodified: all Dart files (`dart-plugin/lib`), pubspec.yaml, LICENSE, Java plugin class, AndroidManifest,
  settings.gradle, gradle.properties.
- MODIFIED by Chess Analyzer (2026-10-14 / 2026-10-17):
  - `android/ffi.cpp` — derived from the plugin's `ios/FlutterStockfish/ffi.cpp`: calls `stockfish_engine_main`
    instead of `main`, passes argv[0] "stockfish-lite", drops iOS-only includes (`patches/android-ffi.cpp.patch`).
    `android/ffi.h` is identical to the plugin's iOS `ffi.h`.
  - `android/CMakeLists.txt` — rewritten: builds the lite engine from `lite/src`, embeds and SHA-256-checks the
    network, renames the engine entry point, -O2, 16 KB page alignment, per-ABI flags (`patches/android-CMakeLists.txt.patch`).
  - `android/build.gradle` — removed the obsolete buildscript/jcenter block (`patches/android-build.gradle.patch`).

## Web engine (web/)
- `stockfish-19-lite-single.js` / `.wasm` / `COPYING.txt`: byte-identical to the files published by the upstream
  author in npm package `stockfish@19.0.0` (archive SHA-256 b1579b00ca456768c637bd5e5313830fb535ade04e87a5da53182c0a5eb6e05d).
  Not modified. Source = `upstream/stockfish.js-19.0.0.tar.gz`.

## Acknowledgements
- Stockfish: by Tord Romstad, Marco Costalba, Joona Kiiski, Gary Linscott and the Stockfish developers (see `AUTHORS`),
  https://stockfishchess.org — free software under the GNU General Public License version 3 (`COPYING`).
- Stockfish.js: by Nathan Rugg / Chess.com, LLC (https://github.com/nmrugg/stockfish.js), GPL-3.0.
- Flutter plugin `stockfish`: by Arjan Aswal (https://github.com/ArjanAswal/stockfish), GPL-3.0.
- NNUE network nn-61e7af4bb97d: by sscg13 (https://github.com/sscg13). Licence CC0 1.0 (see CORRESPONDENCE.md).
- Training data: Stockfish networks are trained on data provided by the Leela Chess Zero project
  (https://lczero.org), made available under the Open Database License (ODbL),
  https://opendatacommons.org/licenses/odbl/1-0/. Whether this specific network used such data was not verified.

## Standalone Android engine program (android-uci/, added 2026-11-26 in package r3)
- `android-uci/CMakeLists.txt` and `android-uci/build.sh` were written by Chess Analyzer. They build the unchanged
  `android/lite/` sources (including the one-line `main.cpp` change above) as a standalone executable using the normal
  Stockfish `main`. Used by Android 1.0.8 (versionCode 19) and later.

## Full Stockfish 19 (package r4, added 2026-12-14)
- Engine source: unchanged — the same `android/lite/src` files as r3 (49 byte-identical upstream files plus the
  one-line `main.cpp` change). The folder name `lite/` is historical: without `USE_LITE_NET` these sources build the
  full engine (bench 2497913, as upstream Stockfish 19).
- NNUE network `android/net/nn-1a298aa575a0.nnue`: name nn-1a298aa575a0, SHA-256
  1a298aa575a085434d29027978dc36867fe9c5bcea9376654b7a8eba1e52dfc2, 98,511,183 bytes. The official Stockfish 19
  network (`EvalFileDefaultName` in `src/evaluate.h`). Source: https://tests.stockfishchess.org/api/nn/nn-1a298aa575a0.nnue.
  Unmodified. Embedded in the binary at build time. Licence: see `CORRESPONDENCE.md` § Network licence (package r4).
- MODIFIED/WRITTEN by Chess Analyzer (2026-12-13):
  - `android/stockfish_net.cmake` — new: downloads (git repository only) and SHA-256-checks the official network and
    places it where incbin embeds it.
  - `android/CMakeLists.txt` — builds the full engine: `USE_LITE_NET` removed, every `src/nnue/features/*.cpp`
    compiled, network from `stockfish_net.cmake` (`patches/android-CMakeLists.txt.patch`, regenerated against the
    plugin 1.8.1 original).
  - `android-uci/CMakeLists.txt` — the same changes for the standalone engine program.
- Web: builds that include the full engine also serve `stockfish-19-single.js` / `.wasm`, byte-identical to the files
  in npm `stockfish@19.0.0` (the same archive as above; JS SHA-256
  72772f8bdd7353e4e24245d946bb831f56bcccf02fa16a779c1b92a6c00e5cc2, WASM SHA-256
  8725c26572762617fd96b2ea83ff130e6640b85815890d682bf8c49db0820721). Not modified; not included in this package
  (99 MB; fetch them from that npm archive). Source = `upstream/stockfish.js-19.0.0.tar.gz`.

## Faster 64-bit ARM engine and shared network (package r5, added 2026-12-31)
- MODIFIED by Chess Analyzer (2026-12-31), in `android/lite/src`. Every change is inside `#ifdef`, so builds that do not
  define these names compile the same code as package r4:
  - `main.cpp` (`NEXA_DOTPROD_ENGINE`): starts the dot product engine in its place where the processor supports it.
  - `engine.cpp`, `numa.h`, `shm.h`, `nnue/network.h`, `nnue/network.cpp` (`NEXA_NET_IMAGE`): use the network from
    `libstockfish_net.so`, mapped by all engine processes, instead of each unpacking its own copy.
  - `nnue/network.h`, `nnue/network.cpp` (`NEXA_WRITE_NET_IMAGE`): writes that unpacked network at build time.
  Diffs against upstream: `patches/<file name>.patch`. All other files in `android/lite/src` are byte-identical to upstream.
- WRITTEN by Chess Analyzer (2026-12-31): `android-uci/write_net_image.cpp`, `android-uci/net_image.S`.
  Changed: `android-uci/CMakeLists.txt`, `android-uci/build.sh`.
- The network itself is unchanged (nn-1a298aa575a0, see above). Its values are only stored unpacked.
- These changes and files are under the GNU General Public License version 3 or, at your option, any later version, like Stockfish.
