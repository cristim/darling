#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w kinds.m -framework Foundation -o kinds || exit 1
echo "== kinds"; perl -e 'alarm 60; exec @ARGV or exit 127' ./kinds 2>/dev/null || echo "status $?"; echo "== end"
