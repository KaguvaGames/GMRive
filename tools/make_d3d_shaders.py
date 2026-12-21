"""Windows: compiles the few Direct3D 11 shaders that Rive's renderer wants ready-made (fxc in Rive's own Makefile), and ours,
into C headers. It uses d3dcompiler_47.dll, which is part of Windows. The headers are kept in the repository: run this only after
a change of Rive's version or of rv_blit.hlsl.
   python tools/make_d3d_shaders.py"""
import ctypes, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parents[1] / 'source/GMRive_gml/extensions/GMRive/source'
RIVE = ROOT / 'third_party/rive/renderer'
GEN = RIVE / 'generated/shaders'
dll = ctypes.WinDLL('d3dcompiler_47')


class Macro(ctypes.Structure):
    _fields_ = [('name', ctypes.c_char_p), ('value', ctypes.c_char_p)]


def blob(p):
    vt = ctypes.cast(ctypes.cast(p, ctypes.POINTER(ctypes.c_void_p))[0], ctypes.POINTER(ctypes.c_void_p))
    ptr = ctypes.WINFUNCTYPE(ctypes.c_void_p, ctypes.c_void_p)(vt[3])(p)
    size = ctypes.WINFUNCTYPE(ctypes.c_size_t, ctypes.c_void_p)(vt[4])(p)
    return ctypes.string_at(ptr, size)


def inline(path):
    return re.sub(r'^#include "([^"]+)"', lambda m: inline(GEN / m.group(1)), path.read_text(encoding='utf-8'), flags=re.M) + '\n'


def build(src, target, defines, entry, name):
    text = src.encode()
    macros = (Macro * (len(defines) + 1))(*[Macro(d.encode(), b'1') for d in defines], Macro(None, None))
    out, err = ctypes.c_void_p(), ctypes.c_void_p()
    hr = dll.D3DCompile(text, ctypes.c_size_t(len(text)), None, macros, None, entry.encode(), target.encode(), 1 << 15, 0, ctypes.byref(out), ctypes.byref(err))
    if hr: sys.exit(blob(err).decode() if err else hex(hr & 0xffffffff))
    # without what only debuggers read: reflection, debug information, names
    strip = ctypes.c_void_p()
    code = blob(out)
    if dll.D3DStripShader(code, ctypes.c_size_t(len(code)), 1 | 2 | 4, ctypes.byref(strip)) == 0: code = blob(strip)
    rows = [', '.join('%d' % b for b in code[i:i + 24]) for i in range(0, len(code), 24)]
    return 'const BYTE %s[] = {\n%s};\n' % (name, ',\n'.join(rows))


HEAD = '// Made by tools/make_d3d_shaders.py\n'
OUT = GEN / 'd3d'
OUT.mkdir(exist_ok=True)
for f, stage, target, extra, out in (
        ('tessellate', 'COMPUTE', 'cs_5_0', [], 'tessellate.comp'), ('color_ramp', 'VERTEX', 'vs_5_0', [], 'color_ramp.vert'),
        ('color_ramp', 'FRAGMENT', 'ps_5_0', [], 'color_ramp.frag'), ('render_atlas', 'VERTEX', 'vs_5_0', [], 'render_atlas.vert'),
        ('render_atlas', 'FRAGMENT', 'ps_5_0', ['ATLAS_FEATHERED_FILL'], 'render_atlas_fill.frag'),
        ('render_atlas', 'FRAGMENT', 'ps_5_0', ['ATLAS_FEATHERED_STROKE'], 'render_atlas_stroke.frag')):
    t = build(inline(RIVE / f'src/shaders/d3d/{f}.hlsl'), target, [stage] + extra, 'main', 'g_main')
    (OUT / (out + '.h')).write_text(HEAD + t, encoding='utf-8', newline='\n')
    print(out, len(t))
B = ROOT / 'src/draw/win/rv_blit.hlsl'
s = B.read_text(encoding='utf-8')
(B.with_suffix('.h')).write_text(HEAD + '#pragma once\n#include <windows.h>\n' + build(s, 'vs_4_0', [], 'vs_main', 'rv_blit_vs') + build(s, 'ps_4_0', [], 'ps_main', 'rv_blit_ps'), encoding='utf-8', newline='\n')
