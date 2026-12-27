#!/bin/bash
# The export names of ModelContainer and ModelContext's init, container and autosaveEnabled, demangled.
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
TBD=$SDK/System/Library/Frameworks/SwiftData.framework/Versions/A/SwiftData.tbd
grep -oE "_\\\$s9SwiftData1[0-9]Model(Container|Context)[A-Za-z0-9_]*" "$TBD" | sort -u | xcrun swift-demangle | sed 's/^.* ---> //' |
	grep -E 'ModelContainer|ModelContext\.(init|container|autosaveEnabled|__allocating_init)' | sed 's/^/R /'
xcrun swiftc -swift-version 5 -sdk "$SDK" -target arm64-apple-macosx15.0 -o probe main.swift probe.swift 2>&1 | grep error: | head -30
[ -x probe ] || { echo "PROBE BUILD FAILED"; exit 1; }
p() { home=$(mktemp -d); HOME=$home CFFIXED_USER_HOME=$home perl -e 'alarm 60; exec @ARGV' ./probe "$@" 2>/dev/null || echo "R $* died rc=$?"; }
for w in memUnnamed memNamed memSameName memShared diskShared emptyList noConfig notSubset notSubsetOnly uncovered uncoveredDisk nilSchema \
	order.nameSubset order.subsetName order.nameDuplicate order.subsetDuplicate order.goodThenName order.goodThenSubset order.goodThenJunk order.junkName \
	erase.disk erase.memory deleteAll.disk deleteAll.memory main weak.otherContext weak.mainContext weak.container after plan variadic; do p $w; done
exit 0
