#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0; S=$(xcrun --show-sdk-path); x="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks -framework Foundation"; q=own/System/iOSSupport/System/Library/PrivateFrameworks; mkdir -p $q/HomeUICommon.framework $q/PhotosUICore.framework own/usr/lib; bad=0; t=catalyst_small_classes.m
clang $x $t -o t || bad=1; clang $x -DDARLING -DROOT="\"$PWD/own\"" $t -o o || bad=1
clang $x -I. -dynamiclib src/HomeUICommon.m -framework UIKit -o $q/HomeUICommon.framework/HomeUICommon || bad=1; clang $x -I. -dynamiclib src/PhotosUICore.m -framework UIKit -framework MapKit -o $q/PhotosUICore.framework/PhotosUICore || bad=1; uname -m
for y in t o; do [ $y = t ] && echo "== apple" || echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./$y 2>/dev/null || { echo "status $?"; bad=1; }; done; echo "== end"; exit $bad
