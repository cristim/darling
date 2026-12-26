#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -w kinds.m -framework Foundation -o kinds && clang -fno-objc-arc -w calls.m -framework Foundation -o calls || exit 1
limit() { perl -e 'alarm shift; exec @ARGV' "$@" < /dev/null 2>&1; }
for l in IDS BiomeLibrary ApplicationFirewall SystemDesktopAppearance IntlPreferences; do echo "== $l"; limit 20 ./kinds $l; echo "status $?"; done
echo "== calls"; n=$(limit 20 ./calls list); echo "$n cases"
for ((i = 0; i < n; i++)); do limit 10 ./calls $i | head -4 | cut -c1-300; s=${PIPESTATUS[0]}; [ $s = 0 ] || echo "case $i: status $s"; done
exit 0
