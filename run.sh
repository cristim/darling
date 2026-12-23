#!/bin/bash
sw_vers
cd probes
r() { echo "##### $1"; clang -O1 -w -framework Foundation -framework CoreGraphics -framework ImageIO -framework NaturalLanguage $1.m -o ../$1.bin 2>/dev/null || { echo NOT COMPILED; return; }; ../$1.bin 2>/dev/null; echo "exit $?"; }
r zero
r numfmt
# zero part, second probe
