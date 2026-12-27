#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx26.0 -o probe main.swift probe.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { perl -e 'alarm 60; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for w in missingParent missingParentNoSave parentIsFile emptyFile junkFile shortJunk readOnlyFile readOnlyDirectory readOnlyDirectoryNew \
	noSaveMissing noSaveExisting appears deleted deletedAll twoContainers reopen; do p $w; done
exit 0
