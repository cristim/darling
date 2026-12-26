#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall filter.m -framework Foundation -o filter || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' ./filter "$@" 2>&1 | grep -v '^$' | head -8 | cut -c1-400; echo "status ${PIPESTATUS[0]}"; }
one data
for f in CMFItemCreateWithEmailAddress CMFItemCreateWithPhoneNumber CreateCMFItemFromString; do
  for a in nil "" someone@example.com SomeOne@Example.com 4155552671 +14155552671 "(415) 555-2671" "not a number"; do one $f "$a"; done
done
one CMFItemCreateWithPhoneNumber 02079460958 gb
one CMFItemCreateWithPhoneNumber 4155552671 us
one CreateCMFItemFromString 02079460958 gb
one CMFItemCreateWithEmailAddress someone@example.com nil add
one CMFItemCreateWithPhoneNumber 4155552671 us add
exit 0
