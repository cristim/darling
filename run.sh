#!/bin/bash
cd "$(dirname "$0")" || exit 1
S=$(xcrun --show-sdk-path); C="-fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks -framework Foundation"; bad=0
clang $C private_stub_apps.m -o t && clang $C probe/cmp.m -o cmp && clang $C -Imine -framework UIKit -dynamiclib -fvisibility=hidden mine/*.m -o mine.dylib || exit 1
echo "== test"; perl -e 'alarm 60; exec @ARGV' ./t 2>/dev/null || bad=1
P=/System/Library/PrivateFrameworks I=/System/iOSSupport$P
perl -e 'alarm 20; exec @ARGV' ./cmp $P/CommonUtilities.framework/CommonUtilities $I/PhoneKit.framework/PhoneKit $I/CallsDialer.framework/CallsDialer $I/UIAccessibility.framework/UIAccessibility > apple.txt 2>/dev/null; echo "apple $? $(wc -l < apple.txt)"
perl -e 'alarm 20; exec @ARGV' ./cmp $PWD/mine.dylib > mine.txt 2>/dev/null; echo "mine $? $(wc -l < mine.txt)"
echo "== differences"; diff apple.txt mine.txt; echo "== apple"; head -30 apple.txt; echo "== end"; exit $bad
