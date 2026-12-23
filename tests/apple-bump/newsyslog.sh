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
need /usr/sbin/newsyslog
f=0; while [ $f -lt 400 ]; do echo "line $f of a log that is large enough to be rotated"; f=$((f + 1)); done > big.log
echo small > small.log
printf '%s 640 2 4 * N\n%s 640 2 400 * N\n' "$W/big.log" "$W/small.log" > conf
/usr/sbin/newsyslog -r -f conf || fail "newsyslog exit $?"
ls -l
[ -f big.log.0 ] && grep -q '^line 399 ' big.log.0 || fail "big.log was not rotated"
! grep -q '^line ' big.log || fail "big.log still has its old lines"
[ "$(stat -f %Lp big.log)" = 640 ] || fail "new big.log has mode $(stat -f %Lp big.log)"
[ ! -e small.log.0 ] && [ "$(cat small.log)" = small ] || fail "small.log was rotated"
pass "rotated by size, small log kept"
