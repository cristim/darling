#!/bin/bash
# Builds our SwiftData (never Apple's) and its tests for both CPUs; a guest runs them.
set -uo pipefail; SDK=$(xcrun --show-sdk-path); bad=0
one() {
  local a=$1 o=out/$1; mkdir -p $o mod/$a
  xcrun swiftc -swift-version 5 -enable-library-evolution -parse-as-library -wmo -module-name SwiftData -sdk "$SDK" \
    -enable-experimental-feature ExtensionMacros -define-availability "SwiftStdlib 5.7:macOS 13.0" -target $a-apple-macosx26.0 \
    -enable-testing -emit-library -emit-module -emit-module-path mod/$a/SwiftData.swiftmodule \
    -Xlinker -install_name -Xlinker @rpath/SwiftDataTesting.dylib SwiftData/*.swift -o $o/SwiftDataTesting.dylib > $a.log 2>&1 || { grep error: $a.log | head; return 1; }
  for t in tests/swiftdata*.swift; do n=$(basename $t .swift)
    xcrun swiftc -swift-version 5 -sdk "$SDK" -target $a-apple-macosx26.0 -I mod/$a $t $o/SwiftDataTesting.dylib -Xlinker -rpath -Xlinker @loader_path -o $o/$n > $n.$a.log 2>&1 || { echo "FAILED $a $n"; grep error: $n.$a.log | head -5; return 1; }
  done
  otool -L $o/swiftdata_unique | grep -i swiftdata
}
one x86_64 || bad=1; one arm64 || bad=1; ls -la out/*; exit $bad
