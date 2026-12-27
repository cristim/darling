#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w k.m -framework Foundation -o k || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV or exit 127' ./k 2>/dev/null; echo "== status $?"
