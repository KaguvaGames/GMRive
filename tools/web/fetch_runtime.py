"""Puts Rive's web runtime (npm @rive-app/webgl2-advanced, MIT) into the Included Files of the project.
   python tools/web/fetch_runtime.py [folder of an unpacked package]     without a folder it is downloaded from npm and checked"""
import base64, hashlib, io, json, pathlib, sys, tarfile, urllib.request
VERSION = '2.61.0'
OUT = pathlib.Path(__file__).resolve().parents[2] / 'source/GMRive_gml/datafiles'
NAMES = ('webgl2_advanced.mjs', 'rive.wasm', 'rive_fallback.wasm')
if sys.argv[1:]:
    files = {n: (pathlib.Path(sys.argv[1]) / n).read_bytes() for n in NAMES}
else:
    info = json.load(urllib.request.urlopen(f'https://registry.npmjs.org/@rive-app/webgl2-advanced/{VERSION}'))['dist']
    data = urllib.request.urlopen(info['tarball']).read()
    kind, want = info['integrity'].split('-', 1)
    if base64.b64encode(hashlib.new(kind, data).digest()).decode() != want: raise SystemExit('the download is damaged')
    tar = tarfile.open(fileobj=io.BytesIO(data))
    files = {n: tar.extractfile('package/' + n).read() for n in NAMES}
js = files['webgl2_advanced.mjs'].decode()
END = 'export default Rive;'
if js.count(END) != 1: raise SystemExit('the runtime has another shape than expected')
# a plain script instead of a module: many web servers don't know .mjs, and GMRive.js finds it under a name of our own
head = f"/* Rive's web runtime, @rive-app/webgl2-advanced {VERSION}. MIT License, Copyright (c) Rive. Only its last line was changed. */\n"
(OUT / 'rive.js').write_bytes((head + js.replace(END, 'window.GMRive_runtime = Rive;')).encode())
for n in NAMES[1:]: (OUT / n).write_bytes(files[n])
print({p.name: p.stat().st_size for p in OUT.glob('rive*')})
