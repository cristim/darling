#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -w where.m -framework Foundation -o mac || exit 1
clang -w -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" where.m -framework Foundation -o catalyst || exit 1
C=/System/Library/PrivateFrameworks/PassKitCore.framework/PassKitCore; K=/System/Library/Frameworks/PassKit.framework/PassKit
for a in "mac $C" "mac $K" "catalyst $C" "catalyst /System/iOSSupport$C" "catalyst /System/iOSSupport$K"; do echo "== $a"; perl -e 'alarm shift; exec @ARGV' 20 ./$a 2>&1 < /dev/null; echo "status $?"; done
exit 0
