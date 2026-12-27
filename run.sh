#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path)
clang -w -target x86_64-apple-ios26.0-macabi -isysroot "$S" v.m -framework Foundation -o v || exit 1
echo "== v"; perl -e 'alarm 20; exec @ARGV' ./v
