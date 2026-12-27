#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w keys.m -framework Foundation -o keys && clang -fno-objc-arc -w m.m -framework Foundation -o m || exit 1
echo "== keys"; perl -e 'alarm 60; exec @ARGV' ./keys 2>/dev/null || echo "status $?"
echo "== m"; for i in $(seq 0 12); do perl -e 'alarm 15; exec @ARGV' ./m $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
