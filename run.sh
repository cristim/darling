#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; x="-fno-objc-arc -w -target $(uname -m)-apple-ios26.0-macabi -isysroot $(xcrun --show-sdk-path) -framework Foundation"; clang $x k.m -o k || exit 1; clang $x j.m -o j || exit 1; uname -m; perl -e 'alarm 45; exec @ARGV or exit 127' ./j > oj 2>/dev/null
while read -r n p; do (perl -e 'alarm 45; exec @ARGV or exit 127' ./k "$p" "$n.names" > "o$n" 2>/dev/null; echo "status $?" >> "o$n") & done < libs.txt; wait
echo "== i"; cat oj; while read -r n p; do echo "library $n"; cat "o$n"; done < libs.txt; echo "== end"
