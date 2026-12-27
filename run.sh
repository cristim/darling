#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
S=$(xcrun --show-sdk-path); ios="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks"; q=own/System/iOSSupport/System/Library/PrivateFrameworks; p=$q/HomeUI.framework; mkdir -p $p $q/Home.framework; bad=0
clang $ios homeui_framework.m -framework Foundation -o t & a=$!; clang $ios -DDARLING -DROOT="\"$PWD/own\"" homeui_framework.m -framework Foundation -o o & b=$!
(clang $ios -I. -dynamiclib src/Home.m src/ob.m -framework Foundation -framework UIKit -install_name "$PWD/$q/Home.framework/Home" -o $q/Home.framework/Home && clang $ios -I. -fvisibility=hidden -dynamiclib src/HomeUI.m $q/Home.framework/Home -framework Foundation -framework UIKit -framework CoreGraphics -install_name "$PWD/$p/HomeUI" -o $p/HomeUI) & c=$!
for x in $a $b $c; do wait $x || bad=1; done; uname -m
for x in t o; do [ $x = t ] && echo "== apple" || echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./$x 2>/dev/null || { echo "status $?"; bad=1; }; done; echo "== end"; exit $bad
