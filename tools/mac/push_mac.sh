#!/bin/bash
# Copies this repository to a Mac: push_mac.sh <ssh name> (its folder there: ~/gmx/gmrive/ext)
cd "$(dirname "$0")/../.."
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude='*.zip' --exclude=./trial --exclude=docs . |
  ssh -o BatchMode=yes "${1:?ssh name of the Mac}" 'mkdir -p ~/gmx/gmrive/ext && cd ~/gmx/gmrive/ext && tar xf -' 2>&1 | grep -v future
