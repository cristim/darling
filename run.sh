#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w h.m -framework Foundation -framework CoreGraphics -o h || exit 1
echo "== h"; for i in $(seq 0 10); do perl -e 'alarm 5; exec @ARGV or exit 127' ./h $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
