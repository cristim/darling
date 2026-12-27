#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
echo "== APPLE"
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in 1 2 3 4 5 6 7 8 9; do echo "-- case $i"; perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null; echo "rc $?"; done
exit 0
