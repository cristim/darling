#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" k.m -framework Foundation -o k || exit 1
echo "== i"; perl -e 'alarm 50; exec @ARGV or exit 127' ./k 2>/dev/null; echo "status $?"; echo "== end"
