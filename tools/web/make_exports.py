"""Writes the last part of GMRive.js: one function for each export of the C++, after a change of spec.gmidl (tools/extgen.sh calls it)"""
import pathlib, re
X = pathlib.Path(__file__).resolve().parents[2] / 'source/GMRive_gml/extensions/GMRive'
MARK = '(made by tools/web/make_exports.py)\n'
names = re.findall(r'^GMEXPORT \S+ __EXT_NATIVE__(\w+)\(', (X / 'source/code_gen/native/GMRiveInternal_exports.h').read_text(encoding='utf-8'), re.M)
p = X / 'GMRive.js'
t = p.read_text(encoding='utf-8')
t = t[:t.index(MARK) + len(MARK)] + ''.join(f"function __EXT_NATIVE__{n}() {{ return GMRive_web('{n}', arguments); }}\n" for n in names)
p.write_text(t, encoding='utf-8', newline='\n')
missing = [n for n in names if not re.search(r'api\.' + n + r' = ', t)]
if missing: raise SystemExit('GMRive.js lacks ' + ', '.join(missing))
print('GMRive.js:', len(names), 'functions')
