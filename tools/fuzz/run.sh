#!/bin/bash
# Mac, after rv_mac_build.sh with KEEP=1: builds the fuzz program from the same object files and runs it on the test file.
#     bash tools/fuzz/run.sh [how many]
cd "$(dirname "$0")/../.."; S=source/GMRive_gml/extensions/GMRive/source; O="${TMPDIR:-/tmp}/gmrive_mac/arm64"; B="${TMPDIR:-/tmp}/gmrive_fuzz"; R=$S/third_party/rive
D=$(grep -m1 "DEFINES" "$O/build.ninja" >/dev/null; awk '/tp_rive.dir\/rive\/src\/component.cpp.o:/{f=1} f&&/DEFINES =/{sub(/.*DEFINES = /,"");print;exit}' "$O/build.ninja")
eval clang++ -std=c++17 -O1 -w $D -I$R/include -I$R/dependencies tools/fuzz/fuzz.cpp $R/utils/no_op_factory.cpp $(find $O/third_party/CMakeFiles -name '*.o' | grep -v "metal\|/gl/" | tr '\n' ' ') -framework Foundation -framework CoreText -framework CoreGraphics -framework ImageIO -framework Metal -framework QuartzCore -o "$B" 2> "$B.log" || { grep -m12 "error\|Undefined\|\"" "$B.log"; exit 1; }
N=${1:-3000}; bad=0; s=0
while [ $s -lt $N ]; do
  "$B" source/GMRive_gml/datafiles/gmrive_test.riv $s $((N - s)) > "$B.out" 2>/dev/null; rc=$?
  if [ $rc = 0 ]; then tail -1 "$B.out"; break; fi
  last=$(tail -1 "$B.out"); echo "seed $last: $([ $rc = 142 ] && echo hangs || echo "crashes ($rc)")"; bad=$((bad + 1)); s=$((last + 1)); [ $bad -ge 15 ] && break
done
echo "$bad bad of $N"
