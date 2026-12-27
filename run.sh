#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path); K="-target x86_64-apple-ios26.0-macabi -isysroot $S"; r=0
clang -fno-objc-arc -w keys.m -framework Foundation -o keys || r=1; clang -fno-objc-arc -w $K num.m -framework Foundation -o num || r=1
echo "== keys"; ./keys; echo "== numbers"; for i in $(seq 0 14); do perl -e 'alarm 15; exec @ARGV' ./num $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"; exit $r
