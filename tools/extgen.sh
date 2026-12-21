#!/bin/bash
# Usage: extgen.sh <ssh name of the Mac with ~/tools/extgen>
set -e
cd "$(dirname "$0")/.."
python tools/gen_project.py
M=${1:?ssh name of the Mac}
E=source/GMRive_gml/extensions/GMRive
tar cf - --exclude=out --exclude=third_party --exclude=src --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' --exclude='*.a' $E source/GMRive_gml/scripts source/GMRive_gml/extensions/ExtensionCore \
  | ssh "$M" 'mkdir -p ~/gmx/gmrive_gen/docs && cd ~/gmx/gmrive_gen && rm -rf source && tar xf - && cd '$E'/source && mkdir -p src third_party && ~/tools/extgen/extgen --config config.json 2>&1 | tail -15 >&2 && cd ~/gmx/gmrive_gen && tar cf - --exclude=src/CMakeLists.txt --exclude=third_party --exclude=src source' | tar xf -
# our changes to what extgen writes
python tools/patch_after_extgen.py
python tools/web/make_exports.py
