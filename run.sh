#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w keys.m -framework Foundation -o keys && clang -fno-objc-arc -w kinds.m -framework Foundation -o kinds || exit 1
for k in kinds keys; do echo "== $k"; perl -e 'alarm 60; exec @ARGV' ./$k 2>/dev/null || echo "status $?"; done; echo "== end"
