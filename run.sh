#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
S=$(xcrun --show-sdk-path); ios="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S"; p=own/System/iOSSupport/System/Library/PrivateFrameworks/Home.framework; mkdir -p $p; bad=0
clang $ios home_framework.m -framework Foundation -o t & a=$!; clang $ios -DDARLING -DROOT="\"$PWD/own\"" home_framework.m -framework Foundation -o o & b=$!
clang $ios -I. -fvisibility=hidden -dynamiclib src/Home.m -framework Foundation -install_name "$PWD/$p/Home" -o $p/Home & c=$!
for x in $a $b $c; do wait $x || bad=1; done; uname -m
for x in t o; do [ $x = t ] && echo "== apple" || echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./$x 2>/dev/null || { echo "status $?"; bad=1; }; done; echo "== end"; exit $bad
