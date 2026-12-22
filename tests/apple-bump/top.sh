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
need /usr/bin/top
out=$(/usr/bin/top -l 1 2>&1) || fail "exit $?: $(echo "$out" | tail -3 | tr '\n' ' ')"
echo "$out"
echo "$out" | grep -qE '^Processes: [1-9][0-9]* total' || fail "no process count"
echo "$out" | grep -q '^PhysMem: [0-9]' || fail "no PhysMem line"
echo "$out" | grep -qE "^$$[*+-]? " || fail "own shell $$ not listed"
pass "$(echo "$out" | grep -m1 '^PhysMem')"
