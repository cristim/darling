#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in plain plain-fetched m-nil m-nil-fetched m-nil-separate h-nil zero zero-fetched hbest hbest-fetched mbest mbest-fetched hbest-mbest hbest-mbest-fetched; do
	perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null || echo "RESULT $i rc $?"; done
exit 0
