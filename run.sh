#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w f.m -framework Foundation -framework CoreGraphics -o f || exit 1
for i in $(seq 0 15); do (perl -e 'alarm 25; exec @ARGV or exit 127' ./f $i > o$i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e" >> o$i) & [ $((i % 6)) = 5 ] && wait; done; wait
echo "== i"; for i in $(seq 0 15); do cat o$i; done; echo "== end"
