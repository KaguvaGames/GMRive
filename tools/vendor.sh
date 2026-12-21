#!/bin/bash
# Fetches the exact sources of Rive and of the libraries it uses (checked by SHA-256), keeps the files that are compiled and
# writes them to source/GMRive_gml/extensions/GMRive/source/third_party. Nothing in them is changed, except what
# tools/vendor_patches.py says. Usage: tools/vendor.sh [folder for downloads]      Needs: curl, tar, python with "ply"
set -e
cd "$(dirname "$0")/.."
ROOT=$PWD
W=${1:-${TEMP:-/tmp}/GMRive_vendor}
mkdir -p "$W/dl" "$W/x"
TP=$ROOT/source/GMRive_gml/extensions/GMRive/source/third_party
get() # name url sha256 [tar options]
{
  local n=$1 u=$2 s=$3; shift 3
  [ -f "$W/dl/$n.tgz" ] || curl -fsSL "$u" -o "$W/dl/$n.tgz"
  echo "$s *$W/dl/$n.tgz" | sha256sum -c --quiet
  [ -d "$W/x/$n" ] || { mkdir -p "$W/x/$n.part"; tar xzf "$W/dl/$n.tgz" -C "$W/x/$n.part" --strip-components=1 "$@"; mv "$W/x/$n.part" "$W/x/$n"; }
}
G=https://codeload.github.com
get rive $G/rive-app/rive-runtime/tar.gz/refs/tags/runtime-v0.1.998 e1b3d1097ccffb4096d094d3957b2295f3027dc4352c1867ec0dc3dd961f50fc --wildcards '*/src/*' '*/include/*' '*/renderer/*' '*/decoders/*' '*/utils/*' '*/dependencies/*' '*/LICENSE'
get harfbuzz $G/rive-app/harfbuzz/tar.gz/08d34675f64b1ac4880f4f10c9fd474a56dd4399 0c36546f9cadbed2a5c3d7b29cb94024bdbf553fb7cde7278a24a3938c195bc0 --wildcards '*/src/*' '*/COPYING'
get sheenbidi $G/Tehreer/SheenBidi/tar.gz/refs/tags/v2.6 f538f51a7861dd95fb9e3f4ad885f39204b5c670867019b5adb7c4b410c8e0d9 --wildcards '*/Headers/*' '*/Source/*' '*/LICENSE'
get yoga $G/rive-app/yoga/tar.gz/refs/tags/rive_yoga_b40b7659aa14 0048465a5d12ab6d4d2e95e4eb2b38bf6e888f2f0fd4cf6f19fafa26fa9ebd07
get zlib $G/madler/zlib/tar.gz/refs/tags/v1.3.1 17e88863f3600672ab49182f217281b6fc4d3c762bde361935e436a95214d05c
get libpng $G/pnggroup/libpng/tar.gz/refs/tags/v1.6.43 fecc95b46cf05e8e3fc8a414750e0ba5aad00d89e9fdf175e94ff041caf1a03a
get libjpeg $G/rive-app/libjpeg/tar.gz/refs/tags/v9f d5cecb9446dd97240d41a69e3caa2adac42cade83d8b107bca20780f82617c40
get libwebp $G/webmproject/libwebp/tar.gz/refs/tags/v1.4.0 12af50c45530f0a292d39a88d952637e43fb2d4ab1883c44ae729840f7273381
rm -rf "$W/tp"
mkdir -p "$W/tp"
cd "$W/x"
T=$W/tp
keep() { (cd "$1" && tar cf - "${@:3}") | (mkdir -p "$T/$2" && cd "$T/$2" && tar xf -); }
keep rive rive LICENSE include src dependencies/jconfig.h $(cd rive && ls dependencies/rive_{harfbuzz,yoga,png,libjpeg}*.h) decoders/include decoders/src utils/no_op_factory.cpp \
  renderer/include renderer/glad renderer/src
R=$T/rive
# parts that this extension does not compile: scripting, Vulkan, WebGPU, Direct3D 12, the drawing API for scripts
rm -rf "$R/src/lua" "$R/src/wasm" "$R/src/scriptnet" "$R/renderer/src/vulkan" "$R/renderer/src/webgpu" "$R/renderer/src/d3d12" \
  "$R/renderer/include/rive/renderer/webgpu" "$R/renderer/include/rive/renderer/vulkan"
find "$R/renderer/src/ore" -mindepth 1 -maxdepth 1 ! -name 'ore_binding_map.cpp' ! -name 'ore_bind_group_layout.cpp' ! -name '*.hpp' -exec rm -rf {} +
keep harfbuzz harfbuzz COPYING src
find "$T/harfbuzz/src" -type f ! -name '*.h' ! -name '*.hh' ! -name '*.cc' -delete
find "$T/harfbuzz/src" \( -name 'test*' -o -name 'main.cc' -o -name '*gobject*' -o -name '*cairo*' -o -name '*directwrite*' -o -name '*uniscribe*' -o -name '*gdi*' -o -name '*graphite*' -o -name '*wasm*' -o -name '*icu*' -o -name '*glib*' \) -type f -delete
rm -rf "$T/harfbuzz/src/"{rust,wasm,ms-use,update-unicode-tables} 
keep sheenbidi sheenbidi LICENSE Headers Source
keep yoga yoga LICENSE yoga
keep zlib zlib LICENSE $(cd zlib && ls *.c *.h)
keep libpng libpng LICENSE $(cd libpng && ls png*.c png*.h | grep -v pngtest) arm
cp libpng/scripts/pnglibconf.h.prebuilt "$T/libpng/pnglibconf.h"
keep libjpeg libjpeg README $(cd libjpeg && ls j*.c j*.h | grep -v 'jconfig\|jmemdos\|jmemmac\|jmemname\|jmemnobs\|jpegtran')
cp rive/dependencies/jconfig.h "$T/libjpeg/jconfig.h"
keep libwebp libwebp COPYING PATENTS src
find "$T/libwebp" -name '*.am' -delete -o -name '*.rc' -delete -o -name '*.in' -delete
# the shaders as text in C++ headers (Rive's own script)
mkdir -p "$T/rive/renderer/generated/shaders"
(cd "$R/renderer/src/shaders" && python minify.py -o "$T/rive/renderer/generated/shaders" $(ls *.glsl *.vert *.frag *.comp) > "$W/minify.log")
rm -rf "$R/renderer/src/shaders/__pycache__"
cd "$ROOT"
python tools/vendor_patches.py "$T"
mkdir -p "$TP"
# Direct3D's shaders are compiled on Windows (tools/make_d3d_shaders.py): keep them
[ -d "$TP/rive/renderer/generated/shaders/d3d" ] && cp -r "$TP/rive/renderer/generated/shaders/d3d" "$T/rive/renderer/generated/shaders/"
for d in rive harfbuzz sheenbidi yoga zlib libpng libjpeg libwebp; do rm -rf "${TP:?}/$d"; cp -r "$T/$d" "$TP/$d"; done
du -sm --apparent-size "$TP"/*
