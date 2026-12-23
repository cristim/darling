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
need /bin/ps
for a in "" aux "-A -o pid,rss,vsz,time,stime,utime,%mem" "-m" "-M"; do
  /bin/ps $a > out 2> err; rc=$?
  # no process with a terminal is not an error of the columns
  [ -s err ] && { head -3 err; fail "ps $a: message on stderr (exit $rc)"; }
  [ $rc = 0 ] || [ -z "$a" ] || [ "$a" = -m ] || [ "$a" = -M ] || fail "ps $a: exit $rc"
done
set -- $(/bin/ps -o rss=,vsz=,time= -p $$); echo "rss $1 vsz $2 time $3"
[ "${1:-0}" -gt 0 ] && [ "${2:-0}" -gt 0 ] || fail "no memory sizes"
case ${3:-} in *:*) ;; *) fail "no time";; esac
/bin/ps aux | head -1 | grep -q 'RSS.*TIME' || fail "ps aux without RSS and TIME"
for a in "-A -m" "-M -p $$"; do
  /bin/ps $a > out 2> err || { head -3 err; fail "ps $a: exit $?"; }
  [ "$(wc -l < out)" -gt 1 ] && [ ! -s err ] || { head -3 out err; fail "ps $a lists nothing"; }
done
pass "ps columns"
