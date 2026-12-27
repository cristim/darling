#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w k.m -framework Foundation -o km && clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" k.m -framework Foundation -o kc && clang -fno-objc-arc -w q.m -framework Cocoa -o q || exit 1
echo "== kinds"; for x in mac cat; do LIST=$x.txt perl -e 'alarm 60; exec @ARGV or exit 127' ./k${x:0:1} 2>/dev/null; echo "== $x status $?"; done
for i in 0 1 2 3 4; do perl -e 'alarm 10; exec @ARGV or exit 127' ./q $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $i status $e"; done; echo "== end"
