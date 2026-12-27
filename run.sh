#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w g.m -framework Foundation -o g || exit 1
echo "== g"; for i in $(seq 0 15); do perl -e 'alarm 15; exec @ARGV' ./g $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
