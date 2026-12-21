"""Writes LICENSE-THIRD-PARTY.txt from the licence files of third_party (tools/vendor.sh puts them there)"""
import pathlib, re
R = pathlib.Path(__file__).resolve().parents[1]
T = R / 'source/GMRive_gml/extensions/GMRive/source/third_party'
png = (T / 'libpng/LICENSE').read_text(encoding='utf-8')
jpg = (T / 'libjpeg/README').read_text(encoding='latin-1')
a = jpg.index('In plain English'); jpg = 'LEGAL ISSUES (from its README)\n\n' + jpg[a:jpg.index('REFERENCES\n==', a)].rstrip()
parts = [
    ('Rive runtime v0.1.998, with its renderer; and Rive\'s web runtime 2.61.0 (HTML5: rive.js, rive.wasm)', 'https://github.com/rive-app/rive-runtime, https://github.com/rive-app/rive-wasm', (T / 'rive/LICENSE').read_text(encoding='utf-8')),
    ('HarfBuzz, Rive\'s copy', 'https://github.com/rive-app/harfbuzz', (T / 'harfbuzz/COPYING').read_text(encoding='utf-8')),
    ('SheenBidi 2.6', 'https://github.com/Tehreer/SheenBidi', (T / 'sheenbidi/LICENSE').read_text(encoding='utf-8')),
    ('Yoga, Rive\'s copy', 'https://github.com/rive-app/yoga', (T / 'yoga/LICENSE').read_text(encoding='utf-8')),
    ('zlib 1.3.1', 'https://zlib.net', (T / 'zlib/LICENSE').read_text(encoding='utf-8')),
    ('libpng 1.6.43', 'http://www.libpng.org', png),
    ('libjpeg 9f. This software is based in part on the work of the Independent JPEG Group', 'https://ijg.org', jpg),
    ('libwebp 1.4.0', 'https://github.com/webmproject/libwebp', (T / 'libwebp/COPYING').read_text(encoding='utf-8') + '\n' + (T / 'libwebp/PATENTS').read_text(encoding='utf-8')),
    ('OpenGL loader made with glad (Linux, Android)', 'https://github.com/Dav1dde/glad', 'The files that glad makes are in the public domain, or CC0. The OpenGL headers in them:\n\nCopyright (c) 2013-2020 The Khronos Group Inc.\nSPDX-License-Identifier: MIT'),
    ('Noto Sans: in the demo\'s .riv files only, not in your game', 'https://fonts.google.com/noto', (R / 'tools/riv/OFL.txt').read_text(encoding='utf-8')),
]
line = '=' * 100
o = 'GMRive contains the work of others. Give this file with your game, or show its text.\n\nGMRive itself: see LICENSE.\n'
for name, url, text in parts: o += f'\n{line}\n{name}\n{url}\n{line}\n\n{text.strip()}\n'
(R / 'LICENSE-THIRD-PARTY.txt').write_text(o, encoding='utf-8', newline='\n')
print(len(o), 'characters')
