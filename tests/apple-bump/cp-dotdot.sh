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
need /bin/cp
mkdir -p src/sub parent/target && echo new > src/f && echo old > parent/f && echo in > src/sub/g
(cd src/sub && /bin/cp -R .. "$W/parent/target") > out 2>&1; rc=$?; head -3 out
[ $rc != 0 ] || fail "cp -R .. dir exits with 0"
[ "$(cat parent/f)" = old ] || fail "cp -R .. dir wrote over a file next to dir (exit $rc)"
[ ! -e parent/sub ] || fail "cp -R .. dir wrote next to dir (exit $rc)"
/bin/cp -R src/sub/.. parent/target > out 2>&1; rc=$?; head -3 out
[ "$(cat parent/f)" = old ] && [ ! -e parent/sub ] || fail "cp -R x/.. dir wrote next to dir (exit $rc)"
mkdir d && echo 1 > d/ab && echo 2 > a._b && /bin/cp a._b d/ || fail "cp a._b"
[ "$(cat d/a._b 2>/dev/null)" = 2 ] || fail "a._b was not copied"
/bin/cp -R src/ parent/target && [ "$(cat parent/target/sub/g)" = in ] || fail "cp -R src/ dir"
pass "cp stays in the target"
