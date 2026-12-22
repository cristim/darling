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
mkdir -p in/sub out && echo payload-4711 > in/sub/f && ln -s sub/f in/link || fail "setup"
/usr/bin/xar -cf a.xar in || fail "create exit $?"
(cd out && /usr/bin/xar -xf ../a.xar) || fail "extract exit $?"
cmp in/sub/f out/in/sub/f && [ "$(readlink out/in/link)" = sub/f ] || fail "extracted tree differs"
pass "round trip"
