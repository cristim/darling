#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0; p=own/System/Library/PrivateFrameworks/ScreenReader.framework/Versions/A; bad=0; x="-fno-objc-arc -w -framework Foundation -framework CoreGraphics"
clang $x screenreader.m -o t || bad=1; clang $x -DDARLING -DROOT="\"$PWD/own\"" screenreader.m -o o || bad=1
for f in ScreenReader ScreenReaderOutput BrailleTranslation; do d=$p; [ $f = ScreenReader ] || d=$p/Frameworks/$f.framework/Versions/A; mkdir -p $d; clang $x -I. -fvisibility=hidden -dynamiclib src/$f.m -o $d/$f || bad=1; done; uname -m
for y in t o; do [ $y = t ] && echo "== apple" || echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./$y 2>/dev/null || { echo "status $?"; bad=1; }; done; echo "== end"; exit $bad
