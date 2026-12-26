#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -Wall telephonyutilities_functions.m -framework Foundation -o functions || exit 1
clang -fobjc-arc call.m -framework Foundation -o call || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' ./call "$@" 2>&1 | grep -v '^raw' | head -4 | cut -c1-200; }
for n in 1 14 141 +1 +14 +141 2 0301234 0301234567 1234567890 800FLOWERS FLOWERS 555FLOW 1800FLOWERS '*675551234' '*67 5551234' '#31#' '#31#4155552671' 4155552671x '4155552671 ext 12' '5551234;99' '5551234#' '911,1' '+' ','; do one TUFormattedPhoneNumber object "$n" us; done
one TUFormattedPhoneNumber object 4155552671 ca
one TUFormattedPhoneNumber object 4155552671 ''
one TUHomeCountryCode object -AppleLocale en
one TUFormattedPhoneNumber object 5551234
perl -e 'alarm 60; exec @ARGV' ./functions
