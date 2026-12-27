#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w v.m -framework Foundation -o v || exit 1
echo "== v"; for i in $(seq 0 19); do perl -e 'alarm 10; exec @ARGV or exit 127' ./v $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
