#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w k.m -framework Foundation -o k || exit 1
echo "== k"; perl -e 'alarm 30; exec @ARGV' ./k 2>/dev/null || echo "status $?"; echo "== end"
