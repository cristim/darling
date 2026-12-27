#!/bin/bash
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
echo "== APPLE"
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -o probe probe.swift 2>&1 | grep error:
for i in A B C D E F; do for n in 1 2; do echo "-- case $i"; perl -e 'alarm 60; exec @ARGV' ./probe $i 2>/dev/null | tail -2; done; done
echo "== STAGES"
for s in s7tree s8tree s8btree tree; do mkdir -p m-$s
xcrun swiftc -swift-version 5 -enable-library-evolution -parse-as-library -wmo -module-name SwiftData -sdk $SDK \
 -enable-experimental-feature ExtensionMacros -define-availability "SwiftStdlib 5.7:macOS 13.0" -target x86_64-apple-macosx26.0 -enable-testing \
 -emit-library -emit-module -emit-module-path m-$s/SwiftData.swiftmodule -Xlinker -install_name -Xlinker @rpath/SwiftDataTesting.dylib $s/src/*.swift -o m-$s/SwiftDataTesting.dylib 2>&1 | grep error:
for t in $s/tests/*.swift rev2.swift; do [ $t = rev2.swift ] && [ $s != tree ] && continue
xcrun swiftc -swift-version 5 -sdk $SDK -target x86_64-apple-macosx26.0 -I m-$s $t m-$s/SwiftDataTesting.dylib -Xlinker -rpath -Xlinker $PWD/m-$s -o t 2>&1 | grep error:
perl -e 'alarm 100; exec @ARGV' ./t > log 2>&1; echo "STAGE $s $(basename $t) rc $? fail $(grep -c ^FAIL log)"; [ $t = rev2.swift ] && grep '^R ' log; done; done
exit 0
