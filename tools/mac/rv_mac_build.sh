#!/bin/bash
# Mac: builds libGMRive.dylib for Apple's and Intel's processors.      bash tools/mac/rv_mac_build.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; E="$ROOT/source/GMRive_gml/extensions/GMRive"
export PATH="$HOME/tools/bin:$PATH"; O="${TMPDIR:-/tmp}/gmrive_mac"; [ -n "${KEEP:-}" ] || rm -rf "${O:?}"; mkdir -p "$O"   # KEEP=1: only what changed
for a in arm64 x86_64; do
  (cd "$E/source" && cmake --preset macos-release -B "$O/$a" -DCMAKE_OSX_ARCHITECTURES=$a > "$O/$a.log" 2>&1 && cmake --build "$O/$a" >> "$O/$a.log" 2>&1) \
    || { echo "BUILD FAILED ($a)"; grep -E "error|Undefined|referenced" "$O/$a.log" | head -20; tail -5 "$O/$a.log"; exit 1; }
  f=$(find "$O/$a" -name libGMRive.dylib | head -1); [ -n "$f" ] || f="$E/libGMRive.dylib"; cp "$f" "$O/$a.dylib"
done
lipo -create "$O/arm64.dylib" "$O/x86_64.dylib" -output "$E/libGMRive.dylib"; codesign -f -s - "$E/libGMRive.dylib" 2>/dev/null
lipo -info "$E/libGMRive.dylib"; ls -l "$E/libGMRive.dylib"; vtool -show-build "$O/arm64.dylib" | grep -E "minos"
echo "functions: $(nm -gU "$O/arm64.dylib" | grep -c EXT_NATIVE) $(nm -gU "$O/x86_64.dylib" | grep -c EXT_NATIVE), other: $(nm -gU "$O/arm64.dylib" | grep -vc EXT_NATIVE || true)"
echo "paths: $(strings -a "$E/libGMRive.dylib" | grep -c "$HOME" || true)"
