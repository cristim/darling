#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w t.m -framework Foundation -o t || exit 1
echo "== t"; for i in $(seq 0 8); do perl -e 'alarm 10; exec @ARGV or exit 127' ./t $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
