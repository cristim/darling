#!/bin/bash
cd "$(dirname "$0")" || exit 1
S=$(xcrun --show-sdk-path); clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S private_stub_apps.m -framework Foundation -o t || exit 1
echo "== test"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null; e=$?; echo "== end $e"; exit $e
