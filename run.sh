#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" f.m -framework Foundation -o f || exit 1
echo "== i"; ./f 2>/dev/null; echo "status $?"; k=0; for n in $(seq 78 100) 110 120 150 200 300 500 1000; do (./f $n > o$n 2>/dev/null || echo "$n status $?" > o$n) & k=$((k+1)); [ $((k % 6)) = 0 ] && wait; done; wait
for n in $(seq 78 100) 110 120 150 200 300 500 1000; do cat o$n; done; echo "== end"
