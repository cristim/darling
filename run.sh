#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx26.0 -o probe main.swift probe.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { perl -e 'alarm 60; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for d in mem disk; do
	for f in ReqNullifyInv ReqNullifyBare ReqCascadeInv ReqCascadeBare Lone; do for side in parent kid; do p $f $side $d; done; done
	for f in OptNullifyInv OptNullifyBare OptCascadeInv OptCascadeBare; do p $f kid $d; done
	for w in all both holder; do p deny $w $d; done
done
for w in unnamed sameName sameURL distinct; do p configurations $w; done
p lengths
exit 0
