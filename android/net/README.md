# Stockfish 19 network (package r4)

`nn-1a298aa575a0.nnue` — the official Stockfish 19 network (Stockfish's default
`EvalFileDefaultName` in `android/lite/src/evaluate.h`), 98,511,183 bytes,
SHA-256 `1a298aa575a085434d29027978dc36867fe9c5bcea9376654b7a8eba1e52dfc2`.

- The release zip of this package contains the file here.
- The git repository does not (size). `android/stockfish_net.cmake` downloads it from
  https://tests.stockfishchess.org/api/nn/nn-1a298aa575a0.nnue into this folder on the
  first build and stops if the checksum differs.

Licence: see `CORRESPONDENCE.md` § Network licence (package r4).
