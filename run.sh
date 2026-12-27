#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx26.0 -o probe main.swift probe.swift spy.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { perl -e 'alarm 120; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for l in nil:1 0:nil 0:0 nil:4 2:9 9:nil 0:2 -1:nil nil:-1 2:1; do for w in fetch count ids committed; do p window mem $l $w; done; done
for w in fetch count ids committed; do p window disk nil:1 $w; p window disk 0:nil $w; done
p spy mem
exit 0
