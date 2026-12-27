#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in m1 m2 m3 m4 m5 m6 m8 t1 t2 t3 o1 o2 o3 u1; do echo "-- case $i"; perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null; echo "rc $?"; done
exit 0
