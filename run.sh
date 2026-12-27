#!/bin/bash
cd "$(dirname "$0")" || exit 1
S=$(xcrun --show-sdk-path); K="-fno-objc-arc -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks"; bad=0
clang $K -w private_stub_clock.m -framework Foundation -o t || exit 1
echo "== apple"; perl -e 'alarm 60; exec @ARGV' ./t 2>/dev/null || bad=1
for f in src/*.m; do n=$(basename $f .m); p=System/Library/PrivateFrameworks/$n.framework; case $n in *UI) p=System/iOSSupport/$p;; esac; l="-framework Foundation"; case $n in MobileTimer) l="$l -framework Intents";; MobileTimerUI) l="$l -framework UIKit -framework CoreGraphics";; esac
	mkdir -p own/$p; clang $K -w -I. -fvisibility=hidden -dynamiclib $f $l -o own/$p/$n || bad=1; done
clang $K -w -DDARLING -DROOT="\"$PWD/own\"" private_stub_clock.m -framework Foundation -o t_own || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
