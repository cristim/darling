#!/bin/bash
# The test must pass on macOS as a macOS program and as a Mac Catalyst program.
cd "$(dirname "$0")" || exit 1
sdk=$(xcrun --show-sdk-path); arch=$(uname -m); rc=0
swiftc -sdk "$sdk" -target "$arch-apple-macosx26.0" widgetkit_values.swift -o macos || rc=1
swiftc -sdk "$sdk" -target "$arch-apple-ios26.0-macabi" -Fsystem "$sdk/System/iOSSupport/System/Library/Frameworks" \
  -I "$sdk/System/iOSSupport/usr/lib/swift" -L "$sdk/System/iOSSupport/usr/lib/swift" widgetkit_values.swift -o catalyst || rc=1
for kind in macos catalyst; do echo "=== $kind"; perl -e 'alarm 60; exec @ARGV' "./$kind"; s=$?; echo "exit $s"; [ $s = 0 ] || rc=1; done
exit $rc
