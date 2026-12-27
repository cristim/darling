#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in both-low both-high holder-low holder-high holder-nil-low holder-nil-high new-low new-high; do for n in 1 2 3; do
	perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null || echo "RESULT $i rc $?"; done; done
exit 0
