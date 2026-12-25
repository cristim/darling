#!/bin/sh
[ -n "${APPLE_BUMP_BASH:-}" ] || { APPLE_BUMP_BASH=1; export APPLE_BUMP_BASH; exec /bin/bash "$0" "$@"; }
# exit 0 pass, 1 fail, 77 skipped (not a pass)
set -u
ulimit -c 0
fail() { echo "RESULT FAIL $*"; exit 1; }
pass() { echo "RESULT PASS $*"; exit 0; }
skip() { echo "RESULT SKIP $*"; exit 77; }
need() { local f; for f; do [ -x "$f" ] || skip "no $f in the guest"; done; }
W=$(mktemp -d /tmp/applebump.XXXXXX) && cd "$W" || fail "no work directory"
need /usr/bin/cal /usr/bin/ncal /usr/bin/tsort /usr/bin/units /usr/bin/calendar
cal 2 2024 > cal.out || fail "cal exit $?"
cat cal.out
grep -q 'February 2024' cal.out && grep -q '29' cal.out && ! grep -q '30' cal.out || fail "cal 2 2024"
[ "$(ncal -e 2026 | tr -s ' ')" = 'April 5 2026' ] || fail "ncal -e: $(ncal -e 2026)"
[ "$(printf 'socks shoes\ntrousers shoes\ntrousers belt\nshoes door\nbelt door\n' | tsort | tail -1)" = door ] || fail "tsort order"
printf 'a b\nb a\n' | tsort > cycle.out 2> cycle.err
grep -qi cycle cycle.err || fail "tsort did not report a cycle"
units '1 inch' cm > units.out 2>&1 < /dev/null
cat units.out
grep -q '\* 2.54' units.out || fail "units"
printf 'Dec 24\tbump test event\nJan 02\tother event\n' > events
calendar -f events -t 24.12.2026 > calendar.out 2> calendar.err || fail "calendar exit $?: $(cat calendar.err)"
cat calendar.out
grep -q 'bump test event' calendar.out && ! grep -q 'other event' calendar.out || fail "calendar"
pass "cal, ncal, tsort, units, calendar"
