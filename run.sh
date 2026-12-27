#!/bin/bash
# The export names of ModelContainer and ModelContext's init, container and autosaveEnabled, demangled.
SDK=$(xcrun --show-sdk-path)
sw_vers -productVersion | sed 's/^/OSVERSION /'
TBD=$SDK/System/Library/Frameworks/SwiftData.framework/Versions/A/SwiftData.tbd
grep -oE "_\\\$s9SwiftData1[23]Model(Container|Context)[A-Za-z0-9_]*" "$TBD" | sort -u | xcrun swift-demangle | sed 's/^.* ---> //' |
	grep -E 'ModelContainer|ModelContext\.(init|container|autosaveEnabled|__allocating_init)' | sed 's/^/R /'
exit 0
