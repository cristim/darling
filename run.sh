#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" h.m -framework Foundation -o h || exit 1
for i in $(seq 0 17); do (perl -e 'alarm 25; exec @ARGV or exit 127' ./h $i > o$i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e" >> o$i) & [ $((i % 6)) = 5 ] && wait; done; wait
echo "== i"; for i in $(seq 0 17); do cat o$i; done; echo "== end"
