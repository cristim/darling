#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path)
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$S" kinds.m -framework Foundation -o kinds || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV' ./kinds 2>/dev/null; echo "status $?"
