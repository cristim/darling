#!/bin/bash
cd "$(dirname "$0")" || exit 1
limit() {
	local seconds=$1 name=$2; shift 2
	echo "=== $name"
	"$@" > "$name.out" 2>&1 < /dev/null &
	local pid=$! i
	for ((i = 0; i < seconds; i++)); do kill -0 $pid 2>/dev/null || break; sleep 1; done
	if kill -0 $pid 2>/dev/null; then echo "stopped after $seconds s"; kill -9 $pid; else wait $pid; echo "status $?"; fi
	head -20 "$name.out" | cut -c1-300
}
SDK=$(xcrun --show-sdk-path); P=System/Library/PrivateFrameworks/AppSupportUI.framework
limit 60 compile-macos clang -Wall values.m -framework CoreGraphics -o values-macos
limit 60 compile-catalyst clang -Wall -target x86_64-apple-ios26.0-macabi -isysroot "$SDK" values.m -framework CoreGraphics -o values-catalyst
limit 60 macos ./values-macos /$P/AppSupportUI NUIContainerViewLengthNoBaseline NUIContainerViewSizeUnbounded NUIContainerViewSizeUseDefault
limit 90 catalyst ./values-catalyst /System/iOSSupport/$P/AppSupportUI NUIContainerViewLengthUseDefault
exit 0
