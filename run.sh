#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
S=$(xcrun --show-sdk-path); r=0
sed 's/"list.txt"/"list-mac.txt"/;s/@"list.txt"/@"list-mac.txt"/' kinds.m > mac.m; sed 's/@"list.txt"/@"list-ios.txt"/' kinds.m > ios.m
clang -fno-objc-arc -w mac.m -framework Foundation -framework AppKit -o mac || r=1
clang -fno-objc-arc -w -target x86_64-apple-ios26.0-macabi -isysroot "$S" ios.m -framework Foundation -o ios || r=1
clang++ -std=c++17 -w caulk.mm -o a_long_process_name_for_caulk || r=1
for k in mac ios; do echo "== kinds $k"; perl -e 'alarm 60; exec @ARGV' ./$k 2>/dev/null; echo "status $?"; done
echo "== caulk"; for a in self parent 1 0 -1 999999; do perl -e 'alarm 20; exec @ARGV' ./a_long_process_name_for_caulk $a 2>&1; echo "status $?"; done
echo "== end"; exit $r
