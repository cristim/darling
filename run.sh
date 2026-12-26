#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
for f in call more; do clang -fobjc-arc -Wall -Wno-unused-variable $f.m -framework Foundation -o $f || exit 1; done
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' "$@" 2>&1 | grep -v '^$' | head -6 | cut -c1-300; echo "status ${PIPESTATUS[0]}"; }
for l in en_US en_GB de_DE; do one ./call TUHomeCountryCode object -AppleLocale $l; done
sudo defaults write -g AppleLocale de_DE; defaults write -g AppleLocale de_DE; one ./call TUHomeCountryCode object; one ./call TUFormattedPhoneNumber object 03012345678; defaults write -g AppleLocale en_US; sudo defaults write -g AppleLocale en_US
one ./call TUFormattedPhoneNumber object 5 US
for n in 5 55 555 5555 55555 555555 5555555 55555555 555555555 4155552671 41555526711 1415 14155 1415555 1415555267 141555526711 +1415 +1415555 011442079460958 18005551212 411 "#31#5551234" "*82" "5551234,,99" "5551234p99" "415.555.2671" " 415 555 2671 " 1-800-FLOWERS "+1 415 555 2671" "4155552671x12"; do one ./call TUFormattedPhoneNumber object "$n" us; done
one ./more dial-out 4155552671; one ./more dial-out +14155552671; one ./more dial-out 911; one ./more dial-out ""
for k in TUDialRequest TUHandle TUPhoneNumber TUCallCenter TUConversationMember NSObject; do one ./more dial-object $k; done
for t in observer-block observer-selector observer-name-second; do one ./more $t; done
one ./more incoming NSObject
exit 0
