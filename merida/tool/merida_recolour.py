"""Merida colour themes for Chess Analyzer (owner request 2026-12-12).

Recolours the Merida set (Armando Hernandez Marroquin, GPLv2+) into Ocean,
Frost, Cosmic and Wood. Shapes are unchanged; the results stay GPLv2+.
Usage: python3 tool/piece_styles/merida_recolour.py assets/pieces/merida assets/pieces
(writes assets/pieces/merida-<theme>/*.svg; deterministic).
Only colour values change: #1f1a17 (outline / dark body) and #fff (light fill).
Each output file gets a dated change notice (GPLv2 section 2(a)).
"""
import pathlib, re, sys

src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
THEMES = {
    # side: (replaces #1f1a17, replaces #fff)
    'ocean':  {'w': ('#0F4C5C', '#DDF6FB'), 'b': ('#0E3F5E', '#7FD3E6')},
    'frost':  {'w': ('#2E5A7C', '#F2F8FD'), 'b': ('#244B70', '#D6EAF8')},
    'cosmic': {'w': ('#33275E', '#EEEAFB'), 'b': ('#3B2272', '#C9B8F2')},
    'wood':   {'w': ('#3A230F', '#FFF4DE'), 'b': ('#2E1A0B', '#E0B47A')},
}


# GPLv2 section 2(a): modified files carry a prominent, dated change notice.
NOTICE = ('<!-- Merida chess piece by Armando Hernandez Marroquin, licensed under '
          'the GNU General Public License version 2 or later. Modified on '
          '2026-12-12 by Nexa Chess: colours changed for the {theme} theme; '
          'shapes unchanged. See LICENSE.txt in this folder. -->')


def recolour(text, dark, light, theme):
    text = text.replace('#1f1a17', dark)
    text = re.sub(r'stop-color="#fff"', f'stop-color="{light}"', text)
    notice = NOTICE.format(theme=theme.capitalize())
    return re.sub(r'(<svg\b[^>]*>)', lambda m: m.group(1) + notice, text, count=1)


for name, sides in THEMES.items():
    d = out / f'merida-{name}'
    d.mkdir(parents=True, exist_ok=True)
    for f in sorted(src.glob('*.svg')):
        dark, light = sides[f.name[0]]
        (d / f.name).write_text(recolour(f.read_text(), dark, light, name))

