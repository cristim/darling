#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -w calls.m -framework Foundation -o calls || exit 1
limit() { perl -e 'alarm shift; exec @ARGV' "$@" < /dev/null 2>&1; }
n=$(limit 20 ./calls list)
for l in en_US de_DE; do defaults write -g AppleLocale $l; echo "== $l, $n cases"; for ((i = 0; i < n; i++)); do [ $l = en_US ] || [ $i -lt 29 ] || break; limit 10 ./calls $i | head -3 | cut -c1-200; done; done
exit 0
