#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -w -target x86_64-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path) -framework Foundation s.m -o s || exit 1
perl -e 'alarm 45; exec @ARGV or exit 127' ./s 2>/dev/null
echo "== demangle"; sed 's/^_//' swift.names | while read -r n; do printf '%s\n  ' "$n"; xcrun swift-demangle --compact "$n"; done
echo "== end"
