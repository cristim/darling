#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
# limit SECONDS NAME COMMAND...: output goes to a file, so that a process that cannot be killed does not hold the log open.
limit() {
	local seconds=$1 name=$2; shift 2
	echo "=== $name $(date -u +%T)"
	"$@" > "$name.out" 2>&1 < /dev/null &
	local pid=$! i
	for ((i = 0; i < seconds; i++)); do kill -0 $pid 2>/dev/null || break; sleep 1; done
	if kill -0 $pid 2>/dev/null; then echo "stopped after $seconds s"; kill -9 $pid; else wait $pid; echo "status $?"; fi
	head -60 "$name.out" | cut -c1-400
}
P=System/Library/PrivateFrameworks/AppSupportUI.framework/AppSupportUI
limit 60 compile-macos clang -fobjc-arc -Wall kinds.m -framework Foundation -o kinds-macos
limit 60 macos ./kinds-macos macos /$P
limit 60 compile-catalyst clang -fobjc-arc -Wall -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" kinds.m -framework Foundation -o kinds-catalyst
limit 90 catalyst ./kinds-catalyst catalyst /System/iOSSupport/$P
exit 0
