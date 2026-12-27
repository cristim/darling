#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" f.m -framework Foundation -o f || exit 1
for i in $(seq 0 10); do (perl -e 'alarm 30; exec @ARGV or exit 127' ./f $i > o$i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e" >> o$i) & [ $((i % 6)) = 5 ] && wait; done; wait
echo "== i"; for i in $(seq 0 10); do cat o$i; done; echo "== end"
