#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" u.m -framework Foundation -o u || exit 1
echo "== u"; perl -e 'alarm 30; exec @ARGV or exit 127' ./u 2>/dev/null; e=$?; echo "== status $e"; exit $e
