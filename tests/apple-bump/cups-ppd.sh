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
need /usr/bin/ppdc /usr/bin/cupstestppd
/usr/bin/ppdc -d out /usr/share/cups/drv/sample.drv || fail "ppdc exit $?"
n=0; for f in out/*.ppd; do [ -f "$f" ] || fail "no PPD files"; n=$((n + 1)); done
grep -h '^\*NickName' out/*.ppd | head -3
/usr/bin/cupstestppd -q -W filters out/*.ppd || { /usr/bin/cupstestppd -W filters out/*.ppd; fail "cupstestppd rejects them"; }
sed '/^\*DefaultPageSize/d' "$f" > broken.ppd
! /usr/bin/cupstestppd -q -W filters broken.ppd || fail "cupstestppd accepts a PPD without DefaultPageSize"
pass "$n PPD files compiled and checked"
