#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w f.m -framework Foundation -framework CoreGraphics -o f || exit 1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path) f.m -framework Foundation -framework CoreGraphics -o fc || exit 1
run() { perl -e 'alarm 25; exec @ARGV or exit 127' ./$1 $2 > $1$2 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $1 $2 status $e" >> $1$2; }
for i in 0 1 2 3 4 5 6 $(seq 10 19); do run f $i & done; wait; for i in $(seq 0 6); do run fc $i & done; wait
echo "== i"; for i in 0 1 2 3 4 5 6 $(seq 10 19); do cat f$i; done; for i in $(seq 0 6); do cat fc$i; done; echo "== end"
