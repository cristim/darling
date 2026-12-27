#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; X="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path) -framework Foundation"
clang $X k.m -o kc && clang $X g.m -o g || exit 1
echo "== kinds"; LIST=cat.txt perl -e 'alarm 60; exec @ARGV or exit 127' ./kc 2>/dev/null; echo "== i"
for i in 0 1 2 3 4; do perl -e 'alarm 15; exec @ARGV or exit 127' ./g $i 2>/dev/null || echo "case $i status $?"; done; echo "== end"
