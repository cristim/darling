#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx26.0 -o probe main.swift probe.swift spy.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { perl -e 'alarm 120; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for s in nil strings ties toone window compare text many pending; do p $s mem; p $s disk; done
p window mem negativeLimit; p window mem negativeOffset
for r in predID predIDIn predTransient predComputed predUppercased predCount sortID sortTransient sortComputed sortNameCount; do p reject mem $r; done
p spy mem
exit 0
