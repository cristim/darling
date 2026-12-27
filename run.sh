#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path)
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$S" consts.m -framework Foundation -o consts || exit 1
echo "== consts"; perl -e 'alarm shift; exec @ARGV' 20 ./consts
