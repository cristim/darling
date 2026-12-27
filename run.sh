#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w f.m -framework Foundation -framework CoreGraphics -o f || exit 1
echo "== f"; for i in $(seq 0 48); do perl -e 'alarm 5; exec @ARGV or exit 127' ./f $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
