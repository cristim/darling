#!/bin/bash
cd "$(dirname "$0")" || exit 1
S=$(xcrun --show-sdk-path); K="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks -I. -Iinc"; bad=0
clang $K private_stub_news.m -framework Foundation -o t || exit 1
for f in src/*.m; do n=$(basename $f .m); p=System/Library/PrivateFrameworks/$n.framework; x="-framework Foundation"; case $n in NewsServicesInternal) p=System/iOSSupport/$p; x="$x -framework UIKit";; NewsTransport) x="$x ProtocolBuffer.tbd";; esac; mkdir -p own/$p; clang $K -fvisibility=hidden -dynamiclib $f $x -o own/$p/$n || exit 1; done
clang $K -DDARLING -DROOT="\"$PWD/own\"" private_stub_news.m -framework Foundation -o t_own || exit 1
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
