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
need /bin/cp /bin/rm /usr/bin/xattr /bin/stat
mkdir -p tree/sub && echo data > tree/sub/f && /usr/bin/xattr -w org.darlinghq.batch kept tree/sub/f &&
	touch -t 200102030405 tree/sub/f || fail "setup"
/bin/cp -pR tree copy || fail "cp exit $?"
[ "$(/usr/bin/xattr -p org.darlinghq.batch copy/sub/f)" = kept ] || fail "xattr not copied"
want=$(/bin/stat -f %m tree/sub/f) got=$(/bin/stat -f %m copy/sub/f)
[ -n "$want" ] && [ "$got" = "$want" ] || fail "time not kept: '$got', want '$want'"
/bin/rm -r copy && [ ! -e copy ] || fail "rm -r left the tree"
pass "cp -p keeps xattr and time, rm -r removes"
