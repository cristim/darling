#!/bin/bash
# Our NLEmbedding overlay source and its test in one program, for both CPUs. The SDK names the vector method differently.
set -uo pipefail; SDK=$(xcrun --show-sdk-path); bad=0
sed -i '' 's/let numbers: \[NSNumber\]? = self\.vector(for/let numbers: [NSNumber]? = self.__vector(for/' s/NLEmbedding.swift
sed -i '' 's/override func vector(for/override func __vector(for/' s/main.swift
grep -c '__vector' s/*.swift
for a in x86_64 arm64; do mkdir -p out/$a
  xcrun swiftc -swift-version 5 -module-name NLTest -sdk "$SDK" -target $a-apple-macosx26.0 s/*.swift -o out/$a/nltest > $a.log 2>&1 || { bad=1; grep error: $a.log | head -20; }
done
nm -g out/$(uname -m)/nltest | grep -c 'NLTest.*enumerateNeighbors'
echo "== macOS"; out/$(uname -m)/nltest; echo "rc=$?"; otool -L out/$(uname -m)/nltest; exit $bad
