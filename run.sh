#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in m9 m10 m11 t1 t1r t2r t2s; do for n in 1 2 3; do echo "-- case $i"; perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null; echo "rc $?"; done; done
exit 0
