#!/bin/bash
# The export names of ModelContainer and ModelContext's init, container and autosaveEnabled, demangled.
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx15.0 -o probe main.swift probe.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { home=$(mktemp -d); HOME=$home CFFIXED_USER_HOME=$home perl -e 'alarm 60; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for w in shared.order shared.reversed shared.names erase.disk erase.memory erase.readOnly deleteAll.disk deleteAll.memory deleteAll.readOnly invalidate.disk invalidate.memory invalidate.disk.erase; do p $w; done
exit 0
