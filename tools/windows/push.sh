#!/bin/bash
# Copies this repository to a Windows test PC: push.sh <ssh name> <folder there, C:/...> [all]      (all: Rive's sources too)
cd "$(dirname "$0")/../.."
D=${2:?folder there}
[ "$3" = all ] || X=--exclude=third_party/*/*
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude='*.zip' --exclude='*.xcframework' --exclude=docs $X . |
  ssh -o BatchMode=yes "${1:?ssh name of the Windows PC}" "powershell -NoProfile -Command \"New-Item -ItemType Directory -Force '$D' | Out-Null; Set-Location '$D'; tar xf -\"" 2>&1 | grep -v "^\*\*\|future"
exit 0
