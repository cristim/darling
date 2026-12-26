#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall call.m -framework Foundation -o call || exit 1
one() { echo "--- $*"; perl -e 'alarm 10; exec @ARGV' ./call "$@" 2>&1 | grep -v '^$' | head -5; echo "status ${PIPESTATUS[0]}"; }
{
one TUBundle object
one TUBlocklistURL object
one TUHomeCountryCode object
one TUCallScreeningRTTEnabled bool
one _TUIsInternalInstall bool
one _TUAssertShouldCrashApplication bool
for n in nil "" 5551234 14155552671 +14155552671 "(415) 555-2671" +442079460958 "+44 20 7946 0958" 02079460958 +49301234567 911 "*67" someone@example.com "not a number"; do
  one TUFormattedPhoneNumber object "$n"
  one TUFormattedPhoneNumber object "$n" gb
  one TUNumberToDial object "$n"
done
for n in nil "" network Phone FaceTime CALL; do one TUStringKeyForNetworkAndProduct object "$n"; done
one TUCountryCodeForIncomingCall object nil
one TUAddLocalNSObserver object nil nil nil
}
