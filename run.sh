#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
K="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path)"
clang $K k.m -framework Foundation -o k && clang $K -DCATALYST q.m -framework Foundation -o qc && clang -fno-objc-arc -w q.m -framework Foundation -o qm || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV or exit 127' ./k 2>/dev/null; echo "== status $?"
for p in qm qc; do echo "== $p"; for i in 0 1 2 3 4 5 6; do perl -e 'alarm 10; exec @ARGV or exit 127' ./$p $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; done; echo "== finished"
