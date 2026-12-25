# Merida chess pieces used in Nexa Chess (source)

Nexa Chess (Android app `com.nextgennexa.chess` and https://mychessplay.web.app)
ships the **Merida** chess piece set by **Armando Hernandez Marroquin** and
four recoloured versions of it as separate image files. The pieces are free
software under the **GNU General Public License, version 2 or later**
(full text in `COPYING`). This package is the complete source of those
images: SVG is the preferred form for modifying them.

## Contents

- `original/` — the 12 Merida SVG files, exactly as distributed by Lichess at
  https://github.com/lichess-org/lila/tree/master/public/piece/merida
  (retrieved 2026-12-12). Not modified.
- `recoloured/ocean`, `recoloured/frost`, `recoloured/cosmic`,
  `recoloured/wood` — the "Merida Ocean / Frost / Cosmic / Wood" sets in the
  app. Modified on 2026-12-12 by Nexa Chess: only colours changed
  (outline / dark fill `#1f1a17` and light fill `#fff`); shapes unchanged.
  Each file carries a dated change notice.
- `tool/merida_recolour.py` — the script that made the recoloured sets:
  `python3 tool/merida_recolour.py original <out-dir>` writes
  `<out-dir>/merida-<theme>/*.svg` (deterministic).
- `SHA256SUMS` — checksums of every file in this package.

## Licence

These images are licensed under the GNU GPL version 2 or (at your option)
any later version. You may copy, modify and redistribute them under those
terms. They come WITHOUT ANY WARRANTY. Nexa Chess distributes them
unchanged (original) or recoloured (as above) inside the app, alongside but
separate from the app's own code.

Questions: nextgennexa.support@gmail.com
