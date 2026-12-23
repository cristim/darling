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
need /usr/bin/xar
mkdir -p dir/Bar dir/bar x && echo 1 > dir/Foo && echo 2 > dir/foo && ln dir/Foo dir/zlink && echo q > dir/Bar/q && echo r > dir/bar/r && echo s > dir/bar/s
[ "$(ls dir | wc -l | tr -d ' ')" = 5 ] || skip "case-insensitive file system"
/usr/bin/xar -cf a.xar dir > out 2>&1 || { head -5 out; fail "create"; }
(cd x && /usr/bin/xar -xf ../a.xar) > out 2>&1 || { head -5 out; fail "extract"; }
diff -r dir x/dir || fail "files are missing or differ"
pass "names that differ in case"
