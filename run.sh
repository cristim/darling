#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w c.m -framework Foundation -framework CoreGraphics -o c || exit 1
echo "== c"; perl -e 'alarm 20; exec @ARGV or exit 127' ./c 2>/dev/null; echo "== end"
