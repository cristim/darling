#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall filter.m -framework Foundation -o filter || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' ./filter "$@" 2>&1 | grep -v '^$' | head -8 | cut -c1-400; echo "status ${PIPESTATUS[0]}"; }
for a in +442079460958 +4930901820 "+44 FLOWERS" 0044301234567 911 1 "a1" "abc 123" "555-FLOWERS" "1-800-FLOWERS" "1@b" "12345678901234567890" "*67" "#31#" "+" "4155552671,,99" "4155552671x12" "1.5" "user123" "10/12" " 4155552671 "; do one CreateCMFItemFromString "$a"; done
defaults write -g AppleLocale de_DE; echo "== home country de"
for a in 030901820 4155552671 +4930901820; do one CreateCMFItemFromString "$a"; done
exit 0
