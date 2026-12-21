"""Changes to extgen's output that have to be made again after every run (tools/extgen.sh calls this)."""
import pathlib, re, subprocess, sys
R = pathlib.Path(__file__).resolve().parents[1]
X = R / 'source/GMRive_gml/extensions/GMRive'
# 1. iOS: a minimum version (extgen sets none, so the library would say the SDK's newest)
p = X / 'source/cmake/apple_mobile/extgen_xcframework_package.cmake'
t = p.read_text(encoding='utf-8')
if 'CMAKE_OSX_DEPLOYMENT_TARGET=15.0' not in t:
    t, n = re.subn(r'(-DCMAKE_OSX_SYSROOT=\S+)', r'\1 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0', t)
    print('iOS minimum version:', n, 'places')
    if not n: raise SystemExit('extgen changed the iOS packaging')
    p.write_text(t, encoding='utf-8', newline='\n')
# 2. HTML5: callbacks
subprocess.run(['perl', str(R / 'tools/patch_extcore_web.pl'), str(R / 'source/GMRive_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml')], check=True)
subprocess.run([sys.executable, str(R / 'tools/patch_callbacks_web.py')], check=True)
# 3. HTML5: GMRive.js is not in extgen's output
p = X / 'GMRive.yy'
t = p.read_text(encoding='utf-8')
if '"GMRive.js"' not in t:
    entry = '''
        {
          "$GMProxyFile": "",
          "%Name": "GMRive.js",
          "name": "GMRive.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },'''
    assert '"ProxyFiles": [' in t
    p.write_text(t.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1), encoding='utf-8', newline='\n')
    print('GMRive.js added to GMRive.yy')
