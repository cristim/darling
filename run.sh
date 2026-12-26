#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall kinds.m -framework Foundation -o kinds-macos || exit 1
clang -fobjc-arc -Wall -target "$(uname -m)-apple-ios26.0-macabi" -isysroot "$(xcrun --show-sdk-path)" kinds.m -framework Foundation -o kinds-catalyst || exit 1
P=System/Library/PrivateFrameworks/AppSupportUI.framework/AppSupportUI
one() { echo "=== $1"; perl -e 'alarm 60; exec @ARGV' "./kinds-$1" "$1" "$2"; echo "status $?"; }
one macos /$P
one catalyst /System/iOSSupport/$P
exit 0
