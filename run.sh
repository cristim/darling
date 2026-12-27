#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path)
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$S" -iframework "$S/System/iOSSupport/System/Library/Frameworks" f.m -framework Foundation -framework UIKit -o f || exit 1
echo "== f"; for c in $(seq 0 24); do perl -e 'alarm 10; exec @ARGV' ./f $c < /dev/null > out.txt 2>&1; s=$?; grep -vE '^	|^[()]|First throw|libc\+\+abi' out.txt; [ $s = 0 ] || echo "case $c status $s"; done
echo "== find"; defaults find ProbeKey 2>&1 | head; defaults find v1x 2>&1 | head
