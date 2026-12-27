#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w i.m -framework Foundation -framework CoreGraphics -o p || exit 1
echo "== i"; for k in $(seq 0 13); do perl -e 'alarm 10; exec @ARGV or exit 127' ./p $k 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $k status $e"; done; echo "== end"
