#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w d.m -framework AppKit -framework QuartzCore -framework CoreVideo -framework IOSurface -framework Foundation -o d || exit 1
echo "== d"; for a in 0,0 0,1 1,{0..2} 2,{0..5} 3,0 4,0 5,0; do perl -e 'alarm 10; exec @ARGV' ./d ${a/,/ } 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $a status $e"; done; echo "== end"
