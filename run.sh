#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" g.m -framework Foundation -o g || exit 1
echo "== g"; perl -e 'alarm 60; exec @ARGV or exit 127' ./g 2>/dev/null; e=$?; echo "== status $e"; exit $e
