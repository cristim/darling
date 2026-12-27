#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w k.m -framework Foundation -o k && clang -fno-objc-arc -w g.m -framework Foundation -framework CoreGraphics -o g || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV or exit 127' ./k 2>/dev/null; echo "== status $?"
echo "== g"; for i in $(seq 0 13); do perl -e 'alarm 10; exec @ARGV or exit 127' ./g $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
