#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0; clang -fno-objc-arc -w k.m -framework Foundation -o k || exit 1
while read -r n p; do (perl -e 'alarm 45; exec @ARGV or exit 127' ./k "$p" "$n.names" > "o$n" 2>/dev/null; echo "status $?" >> "o$n") & done < libs.txt; wait
echo "== i"; while read -r n p; do echo "library $n"; cat "o$n"; done < libs.txt; echo "== end"
