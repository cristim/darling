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
need /usr/bin/notifyutil
name=org.darlinghq.batch.util.$$
/usr/bin/notifyutil -1 "$name" > got.txt 2>&1 &
p=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do
	sleep 1
	/usr/bin/notifyutil -p "$name" > /dev/null || { kill $p; fail "notifyutil -p exit $?"; }
	sleep 1
	kill -0 $p 2>/dev/null || break
done
kill -0 $p 2>/dev/null && { kill $p; fail "the waiting notifyutil never got the post"; }
wait $p || fail "waiting notifyutil exit $?"
grep -q "^$name" got.txt || fail "printed '$(cat got.txt)'"
pass "post received"
