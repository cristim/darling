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
need /bin/mv
o=/Volumes/SystemRoot/dev/shm; [ -w $o ] || skip "no second file system"
o=$(mktemp -d $o/applebump.XXXXXX) || skip "no directory in /dev/shm"
trap 'rm -rf "$o"' EXIT
[ "$(stat -f %d .)" != "$(stat -f %d "$o")" ] || skip "same file system"
mkdir dir && echo d > dir/x && echo f > file && echo g > file2 && echo old > "$o/file" && echo old > "$o/file2"
/bin/mv -f dir file file2 "$o/" > out 2>&1; rc=$?; head -3 out
[ $rc = 0 ] || fail "mv -f exit $rc"
[ "$(cat "$o/dir/x" "$o/file" "$o/file2" | tr '\n' ' ')" = "d f g " ] && [ ! -e dir ] && [ ! -e file ] || fail "wrong result"
pass "mv between file systems"
