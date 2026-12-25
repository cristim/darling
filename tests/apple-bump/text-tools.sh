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
need /usr/bin/sort /usr/bin/sed /usr/bin/base64
[ "$(printf 'b\nc\na\n' | /usr/bin/sort | tr '\n' ,)" = a,b,c, ] || fail "sort"
[ "$(echo foo-boo | /usr/bin/sed -E 's/o+/0/g')" = f0-b0 ] || fail "sed"
[ "$(printf darling | /usr/bin/base64)" = ZGFybGluZw== ] || fail "base64 encode"
[ "$(echo ZGFybGluZw== | /usr/bin/base64 -D)" = darling ] || fail "base64 decode"
pass "sort, sed, base64 give the known output"
