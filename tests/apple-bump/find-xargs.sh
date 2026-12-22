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
need /usr/bin/find /usr/bin/xargs
mkdir -p d/e && echo one > 'd/a b.t' && echo two > d/e/c.t && echo no > d/x.u
out=$(/usr/bin/find d -name '*.t' -print0 | /usr/bin/xargs -0 cat | sort | tr '\n' ,)
[ "$out" = one,two, ] || fail "got '$out'"
pass "found and read both files"
