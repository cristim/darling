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
need /usr/bin/man /usr/bin/col
printf '.TH BATCH 1\n.SH NAME\nbatch \\- marker zebra%d\n' 4711 > batch.1
out=$(PAGER=cat MANPAGER=cat /usr/bin/man ./batch.1 2>&1 | /usr/bin/col -b)
echo "$out"
echo "$out" | grep -q 'marker zebra4711' && echo "$out" | grep -q '^NAME' || fail "page not rendered: $(echo "$out" | head -3 | tr '\n' ' ')"
echo "$out" | grep -q '^\.SH' && fail "page shown unformatted"
pass "local page formatted"
