#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
echo "== INTERFACE"
F=$(find $SDK/System/Library/Frameworks/SwiftData.framework/ -name 'x86_64-apple-macos.swiftinterface' | head -1)
grep -nE -B3 -A32 'class DefaultStore|struct DefaultSnapshot' "$F" | cut -c1-260
grep -nE -A2 'extension SwiftData\.Default(Store|Snapshot)' "$F"
echo "== APPLE"
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in 1 2 3 4 5 6 7 8; do echo "-- case $i"; perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null; echo "rc $?"; done
echo "== OURS"
xcrun swiftc -swift-version 5 -enable-library-evolution -parse-as-library -wmo -module-name SwiftData -sdk $SDK \
 -enable-experimental-feature ExtensionMacros -define-availability "SwiftStdlib 5.7:macOS 13.0" -target x86_64-apple-macosx26.0 -enable-testing \
 -emit-library -emit-module -emit-module-path m/SwiftData.swiftmodule -Xlinker -install_name -Xlinker @rpath/SwiftDataTesting.dylib SwiftData/*.swift -o m/SwiftDataTesting.dylib 2>&1 | grep error:
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -I m rev.swift m/SwiftDataTesting.dylib -Xlinker -rpath -Xlinker $PWD/m -o rev 2>&1 | grep error:
perl -e 'alarm 60; exec @ARGV' ./rev 2>&1 | cut -c1-400
exit 0
