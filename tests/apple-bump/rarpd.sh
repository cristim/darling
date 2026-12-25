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
p=/usr/sbin/rarpd; need $p
# a guest has no /dev/bpf (or no interface to listen on): a fatal error, so rarpd has to exit with 1
$p -d -f -a > out 2>&1 & pid=$!
for i in 1 2 3 4 5 6 7 8 9 10; do kill -0 $pid 2>/dev/null || break; sleep 1; done
if kill -0 $pid 2>/dev/null; then kill -9 $pid; head -5 out; fail "still running after 10 seconds"; fi
wait $pid; rc=$?; head -5 out
[ $rc = 1 ] || fail "exit $rc"
pass "exits with 1"
