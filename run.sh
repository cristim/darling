#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w b.m -framework AppKit -framework QuartzCore -framework Foundation -o b || exit 1
echo "== b"; for a in $(seq -f "0,%g" 0 27) $(seq -f "1,%g" 0 6) $(seq -f "2,%g" 0 10) 3,0 3,1 3,2 4,0 4,1 5,0 5,1 6,0 7,0 7,1 7,2 7,3 8,0 9,0 9,1 10,0 10,1; do perl -e 'alarm 10; exec @ARGV' ./b ${a/,/ } 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $a status $e"; done; echo "== end"
