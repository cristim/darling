#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" k.m -framework Foundation -o k && clang -fno-objc-arc -w n.m -framework Foundation -o n || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV or exit 127' ./k 2>/dev/null; echo "== status $?"
echo "== n"; for i in 0 1 2 3 4; do perl -e 'alarm 10; exec @ARGV or exit 127' ./n $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
