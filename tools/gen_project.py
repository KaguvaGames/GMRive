"""Writes the demo project's .yy / .yyp files: scripts, objects, the room and the included files.
   python tools/gen_project.py            (the extension's own .yy: only when it is missing; extgen patches it)"""
import json, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[1]
GML = ROOT / 'source/GMRive_gml'
X = 'GMRive'


def put(path, text):
    path = GML / path
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_text(encoding='utf-8') != text: path.write_text(text, encoding='utf-8', newline='\n')


def res(kind, name, folder, extra='', version='v1'):
    return '{\n  "$%s":"%s",\n  "%%Name":"%s",\n%s  "name":"%s",\n  "parent":{\n    "name":"%s",\n    "path":"folders/%s.yy",\n  },\n  "resourceType":"%s",\n  "resourceVersion":"2.0",\n}' % (
        kind, version, name, extra, name, folder.split('/')[-1], folder, kind)


def extension():
    path = GML / f'extensions/{X}/{X}.yy'
    if path.exists(): return
    fw = lambda n, embed: {"$GMExtensionFrameworkEntry": "", "%Name": n, "embed": embed, "name": n, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0", "weakReference": False}
    proxy = [(X + '.dll', 6), ('lib%s.dylib' % X, 1), ('lib%s.so' % X, 7)]
    d = {"$GMExtension": "", "%Name": X, "androidactivityinject": None, "androidclassname": X, "androidcodeinjection": "", "androidinject": None, "androidmanifestinject": None,
         "androidPermissions": [], "androidProps": True, "androidsourcedir": "", "author": "Kaguva Games", "classname": X, "copyToTargets": -1,
         "description": "Plays Rive animations and state machines (.riv). Not made or endorsed by Rive", "exportToGame": True, "extensionVersion": "1.0.0",
         "files": [{"$GMExtensionFile": "v1", "%Name": "", "constants": [], "copyToTargets": -1, "filename": X + ".ext", "final": "rive_shutdown", "functions": [], "init": "", "kind": 4, "name": "", "origname": "",
                    "ProxyFiles": [{"$GMProxyFile": "", "%Name": n, "name": n, "resourceType": "GMProxyFile", "resourceVersion": "2.0", "TargetMask": m} for n, m in proxy],
                    "resourceType": "GMExtensionFile", "resourceVersion": "2.0", "uncompress": False, "usesRunnerInterface": False}],
         "gradleinject": None, "hasConvertedCodeInjection": True, "helpfile": "", "HTML5CodeInjection": "", "html5Props": False, "IncludedResources": [], "installdir": "",
         "iosCocoaPodDependencies": "", "iosCocoaPods": "", "ioscodeinjection": "", "iosdelegatename": "", "iosplistinject": "", "iosProps": True,
         "iosSystemFrameworkEntries": [fw(n + '.framework', 0) for n in ('Metal', 'CoreVideo', 'IOSurface', 'QuartzCore', 'OpenGLES', 'CoreText', 'CoreGraphics', 'ImageIO')], "iosThirdPartyFrameworkEntries": [fw(X + '.xcframework', 0)],
         "license": "", "maccompilerflags": "", "maclinkerflags": "-ObjC", "macsourcedir": "", "name": X, "options": [], "optionsFile": "options.json", "packageId": "",
         "parent": {"name": X, "path": f"folders/{X}.yy"}, "productId": "", "resourceType": "GMExtension", "resourceVersion": "2.0", "sourcedir": "", "supportedTargets": -1,
         "tvosclassname": None, "tvosCocoaPodDependencies": "", "tvosCocoaPods": "", "tvoscodeinjection": "", "tvosdelegatename": None, "tvosmaccompilerflags": "", "tvosmaclinkerflags": "",
         "tvosplistinject": None, "tvosProps": False, "tvosSystemFrameworkEntries": [], "tvosThirdPartyFrameworkEntries": []}
    put(f'extensions/{X}/{X}.yy', json.dumps(d, indent=2))


def main():
    extension()
    r = [('extensions', 'ExtensionCore'), ('extensions', X)]
    scripts = {'ExtensionCore_api': 'ExtensionCore', 'ExtensionCore_exports': 'ExtensionCore', X + '_API': X, X + '_Tools': X}
    for p in sorted((GML / 'scripts').glob('scr_rive_*')): scripts[p.name] = 'Demo/Scripts'
    for n, f in scripts.items():
        if f != 'ExtensionCore':
            if not (GML / f'scripts/{n}/{n}.gml').exists(): put(f'scripts/{n}/{n}.gml', '')
            put(f'scripts/{n}/{n}.yy', res('GMScript', n, f, '  "isCompatibility":false,\n  "isDnD":false,\n'))
        r.append(('scripts', n))
    for p in sorted((GML / 'shaders').glob('shd_rive_*')):
        put(f'shaders/{p.name}/{p.name}.yy', res('GMShader', p.name, 'Demo/Scripts', '', '').replace('"resourceVersion":"2.0",\n}', '"resourceVersion":"2.0",\n  "type":1,\n}'))
        r.append(('shaders', p.name))
    for p in sorted((GML / 'objects').glob('obj_rive_*')):
        ev = []
        for e in sorted(p.glob('*.gml')):
            kind, num = e.stem.rsplit('_', 1)
            t = {'Create': 0, 'Destroy': 1, 'Alarm': 2, 'Step': 3, 'Other': 7, 'Draw': 8, 'CleanUp': 12}[kind]
            ev.append('    {"$GMEvent":"v1","%%Name":"","collisionObjectId":null,"eventNum":%s,"eventType":%d,"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},' % (num, t))
        x = '  "eventList":[\n%s\n  ],\n  "managed":true,\n' % '\n'.join(ev)
        y = '''  "overriddenProperties":[],
  "parentObjectId":null,
  "persistent":false,
  "physicsAngularDamping":0.1,
  "physicsDensity":0.5,
  "physicsFriction":0.2,
  "physicsGroup":1,
  "physicsKinematic":false,
  "physicsLinearDamping":0.1,
  "physicsObject":false,
  "physicsRestitution":0.1,
  "physicsSensor":false,
  "physicsShape":1,
  "physicsShapePoints":[],
  "physicsStartAwake":true,
  "properties":[],
'''
        t = res('GMObject', p.name, 'Demo/Objects', x, '')
        t = t.replace('  "parent":{', y + '  "parent":{').replace('"resourceVersion":"2.0",\n}', '"resourceVersion":"2.0",\n  "solid":false,\n  "spriteId":null,\n  "spriteMaskId":null,\n  "visible":true,\n}')
        put(f'objects/{p.name}/{p.name}.yy', t)
        r.append(('objects', p.name))
    room = 'rm_rive_demo'
    tpl = ROOT / 'tools/room_template.yy'
    put(f'rooms/{room}/{room}.yy', tpl.read_text(encoding='utf-8'))
    r.append(('rooms', room))
    files = []
    mask = lambda n: 32 if n in ('rive.js', 'rive.wasm', 'rive_fallback.wasm') else -1   # HTML5 only
    for p in sorted((GML / 'datafiles').rglob('*')):
        if p.is_file():
            d = p.relative_to(GML).parent.as_posix()
            files.append('    {"$GMIncludedFile":"","%%Name":"%s","CopyToMask":%d,"filePath":"%s","name":"%s","resourceType":"GMIncludedFile","resourceVersion":"2.0",},' % (p.name, mask(p.name), d, p.name))
    folders = ['ExtensionCore', X, 'Demo', 'Demo/Objects', 'Demo/Rooms', 'Demo/Scripts']
    put(f'{X}.yyp', '''{
  "$GMProject":"v1",
  "%%Name":"%s",
  "AudioGroups":[
    {"$GMAudioGroup":"v1","%%Name":"audiogroup_default","exportDir":"","name":"audiogroup_default","resourceType":"GMAudioGroup","resourceVersion":"2.0","targets":-1,},
  ],
  "configs":{"children":[],"name":"Default",},
  "defaultScriptType":0,
  "Folders":[
%s
  ],
  "ForcedPrefabProjectReferences":[],
  "IncludedFiles":[
%s
  ],
  "isEcma":false,
  "LibraryEmitters":[],
  "MetaData":{
    "IDEVersion":"2024.14.4.222",
  },
  "name":"%s",
  "resources":[
%s
  ],
  "resourceType":"GMProject",
  "resourceVersion":"2.0",
  "RoomOrderNodes":[
    {"roomId":{"name":"%s","path":"rooms/%s/%s.yy",},},
  ],
  "templateType":"game",
  "TextureGroups":[
    {"$GMTextureGroup":"","%%Name":"Default","autocrop":true,"border":2,"compressFormat":"bz2","customOptions":"","directory":"","groupParent":null,"isScaled":true,"loadType":"default","mipsToGenerate":0,"name":"Default","resourceType":"GMTextureGroup","resourceVersion":"2.0","targets":-1,},
  ],
}''' % (X, '\n'.join('    {"$GMFolder":"","%%Name":"%s","folderPath":"folders/%s.yy","name":"%s","resourceType":"GMFolder","resourceVersion":"2.0",},' % (f.split('/')[-1], f, f.split('/')[-1]) for f in folders),
        '\n'.join(files), X, '\n'.join('    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},' % (n, k, n, n) for k, n in r), room, room, room))
    print(len(r), 'resources,', len(files), 'included files')


main()
