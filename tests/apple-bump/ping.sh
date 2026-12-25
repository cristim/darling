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
for p in /sbin/ping /usr/sbin/ping /usr/bin/ping; do [ -x $p ] && break; done
need $p
out=$($p -c 2 127.0.0.1 2>&1); rc=$?
echo "$out"
[ $rc = 0 ] && echo "$out" | grep -q ' 2 packets received' || fail "exit $rc: $(echo "$out" | tail -2 | tr '\n' ' ')"
pass "2 replies from 127.0.0.1"
