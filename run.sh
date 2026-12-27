#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w k.m -framework Foundation -o k || exit 1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path) k.m -framework Foundation -o kc || exit 1
while read -r n p; do b=k; [[ $p == /System/iOSSupport/* ]] && b=kc; (perl -e 'alarm 45; exec @ARGV or exit 127' ./$b "$p" "$n.names" > "o$n" 2>/dev/null; echo "status $?" >> "o$n") & done < libs.txt; wait
echo "== i"; while read -r n p; do echo "library $n"; cat "o$n"; done < libs.txt; echo "== end"
