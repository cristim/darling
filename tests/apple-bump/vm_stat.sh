#!/bin/sh
[ -n "${APPLE_BUMP_BASH:-}" ] || { APPLE_BUMP_BASH=1; export APPLE_BUMP_BASH; exec /bin/bash "$0" "$@"; }
# exit 0 pass, 1 fail, 77 skipped (not a pass)
set -u
ulimit -c 0
fail() { echo "RESULT FAIL $*"; exit 1; }
pass() { echo "RESULT PASS $*"; exit 0; }
skip() { echo "RESULT SKIP $*"; exit 77; }
need() { local f; for f; do [ -x "$f" ] || skip "no $f in the guest"; done; }
# the host's page size and CPU count, read from the host's /proc through the guest
HOST_PAGESIZE=$(grep -m1 '^KernelPageSize:' /Volumes/SystemRoot/proc/self/smaps | tr -dc 0-9)
[ -n "$HOST_PAGESIZE" ] || fail "cannot read the host page size"
HOST_PAGESIZE=$((HOST_PAGESIZE * 1024))
W=$(mktemp -d /tmp/applebump.XXXXXX) && cd "$W" || fail "no work directory"
need /usr/bin/vm_stat
out=$(/usr/bin/vm_stat 2>&1) || fail "exit $?: $out"
echo "$out"
echo "$out" | grep -q "page size of $HOST_PAGESIZE bytes" || fail "page size line: $(echo "$out" | head -1)"
free=$(echo "$out" | sed -n 's/^Pages free: *\([0-9]*\)\..*/\1/p')
[ "${free:-0}" -gt 0 ] || fail "Pages free '${free}'"
pass "pages free $free"
