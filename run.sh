#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" q.m -framework Foundation -framework CoreGraphics -o qc && clang -fno-objc-arc -w q.m -framework Foundation -framework CoreGraphics -o q || exit 1
echo "== i"; for i in 0 1; do perl -e 'alarm 10; exec @ARGV or exit 127' ./q $i 2>/dev/null || echo "mac $i status $?"; done
for i in $(seq 0 17) 33 40 41 42; do perl -e 'alarm 10; exec @ARGV or exit 127' ./qc $i 2>/dev/null || echo "catalyst $i status $?"; done; echo "== end"
