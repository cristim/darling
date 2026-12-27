#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path); clang -fno-objc-arc -w d.m -framework Foundation -o d || exit 1; clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S d.m -framework Foundation -o dc || exit 1
echo "== d"; for p in d dc; do echo "-- $p"; for n in DateMaskToString DetailDateMaskToString; do for a in "0 0 0" "1 0 0" "2 0 0" "0 1 0" "1 1 0" "0 0 1"; do perl -e 'alarm 15; exec @ARGV' ./$p $n $a 2>/dev/null; e=$?; [ $e = 0 ] || echo "$n $a status $e"; done; done; done; echo "== end"
