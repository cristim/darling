#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -fobjc-arc call.m -framework Foundation -o call && clang -fobjc-arc more.m -framework Foundation -o more || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' "$@" 2>&1 | grep -v '^raw' | head -4 | cut -c1-200; }
f() { one ./call TUFormattedPhoneNumber object "$@"; }
for n in '555-1234 x12' '(415) 555-2671 x12' '4155552671 x 12' '4155552671x' '5551234;99' '5551234 , 99' 0114420 0114420794 01144207946 030 0301 0301234 0301234567 '+44 20 7946 0958' '+33 1 42 68 53 00' '+49 (30) 1234567' '+4' '00442079460958'; do f "$n" us; done
defaults write -g AppleLocale de_DE
one ./call TUHomeCountryCode object
f 5551234; f 4155552671; f 14155552671; f 03012345678
one ./call TUCountryCodeForIncomingCall object nil; one ./more incoming NSObject
defaults write -g AppleLocale en
one ./call TUHomeCountryCode object; one ./call TUCountryCodeForIncomingCall object nil; f 5551234
exit 0
