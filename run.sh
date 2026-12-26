#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -fobjc-arc phone.m -framework Foundation -o phone || exit 1
one() { echo "@ $*"; perl -e 'alarm 10; exec @ARGV' ./phone "$@" 2>&1 | grep -v '^$' | head -4 | cut -c1-260; r=${PIPESTATUS[0]}; [ $r = 0 ] || echo "status $r"; }
one equal 5551234 us 5551234 ca; one equal 5551234 us 5551234 gb; one equal 5551234 us 555-1234 us
one equal 02079460958 gb 02079460958 de; one equal 02079460958 gb +442079460958 gb; one equal 02079460958 gb +442079460958 us
one equal 0044301234567 gb 0044301234567 us; one equal 911 us 911 gb; one equal '' us '' gb
one equal 1-800-FLOWERS us 18003569377 us; one equal +1-800-FLOWERS us 1-800-FLOWERS us; one equal '*674155552671' us 4155552671 us; one equal '4155552671,,99' us 4155552671 us; one equal 4155552671x12 us 4155552671x13 us; one equal 4155552671x12 us 4155552671x12 ca
one styles +1-800-FLOWERS us; one styles +44FLOWERS us; one guess +2471234
exit 0
