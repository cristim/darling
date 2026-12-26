#!/bin/bash
ulimit -c 0
sw_vers
for t in "coretext-font-priority Test.ttf" coretext-sample-strings appkit-font-line-height; do set -- $t; clang -fno-objc-arc $1.m -framework AppKit -framework CoreText -o $1.bin 2>&1 | grep error; shift_name=$1; shift; perl -e 'alarm 60; exec @ARGV' ./$shift_name.bin "$@"; echo "rc $shift_name $?"; done
echo done
