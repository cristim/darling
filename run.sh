#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w n.m -framework Foundation -o n || exit 1
echo "== n"; perl -e 'alarm 20; exec @ARGV or exit 127' ./n 2>/dev/null; echo "== end"
