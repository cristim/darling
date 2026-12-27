#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w s.m -framework Foundation -o s || exit 1
echo "== s"; for i in 0 1 2 3 4 6; do perl -e 'alarm 8; exec @ARGV or exit 127' ./s $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
