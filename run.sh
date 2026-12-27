#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0; p=own/System/Library/PrivateFrameworks/ScreenReaderCore.framework; mkdir -p $p; bad=0; x="-fno-objc-arc -w -framework Foundation"
clang $x screenreadercore.m -o t || bad=1; clang $x -DDARLING -DROOT="\"$PWD/own\"" screenreadercore.m -o o || bad=1; clang $x -I. -fvisibility=hidden -dynamiclib src/ScreenReaderCore.m -o $p/ScreenReaderCore || bad=1; uname -m
for y in t o; do [ $y = t ] && echo "== apple" || echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./$y 2>/dev/null || { echo "status $?"; bad=1; }; done; echo "== end"; exit $bad
