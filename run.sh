#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w a.m -framework Foundation -o a || exit 1
echo "== a"; for i in $(seq 0 11); do perl -e 'alarm 5; exec @ARGV or exit 127' ./a $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
