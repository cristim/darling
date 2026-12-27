#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w c.m -framework AppKit -framework QuartzCore -framework CoreVideo -framework Foundation -o c || exit 1
echo "== c"; for a in 0,{0..3} 1,0 2,0 3,{0..3} 4,0 5,{0..3} 6,{0..2} 7,0 8,{0,1} 9,{0..6} 10,{0,1}; do perl -e 'alarm 10; exec @ARGV' ./c ${a/,/ } 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $a status $e"; done; echo "== end"
