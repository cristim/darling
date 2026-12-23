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
need /bin/cp /usr/bin/install
p=/proc/version; [ -r $p ] || p=/Volumes/SystemRoot/proc/version; [ -r $p ] || skip "no /proc"
want=$(cat $p); [ -n "$want" ] || skip "$p is empty"
/bin/cp $p a || fail "cp"; [ "$(cat a)" = "$want" ] || fail "cp made $(wc -c < a) bytes"
/usr/bin/install -m 600 $p b || fail "install"; [ "$(cat b)" = "$want" ] || fail "install made $(wc -c < b) bytes"
: > empty; echo x > c; /bin/cp empty c && [ ! -s c ] || fail "copy of an empty file"
/usr/bin/install empty d && [ -f d ] && [ ! -s d ] || fail "install of an empty file"
pass "files with size 0"
