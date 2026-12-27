#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w e.m -framework Foundation -framework CoreGraphics -o e || exit 1
echo "== e"; perl -e 'alarm 30; exec @ARGV or exit 127' ./e 2>/dev/null; e=$?; echo "== status $e"; exit $e
