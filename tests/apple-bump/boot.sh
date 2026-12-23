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
# hw.ncpu counts the configured CPUs, which Linux lists as "0-3" or "0"
HOST_NCPU=$(sed 's/.*[-,]//' /Volumes/SystemRoot/sys/devices/system/cpu/possible)
[ -n "$HOST_NCPU" ] || fail "cannot read the host CPU count"
HOST_NCPU=$((HOST_NCPU + 1))
W=$(mktemp -d /tmp/applebump.XXXXXX) && cd "$W" || fail "no work directory"
need /usr/sbin/sysctl /usr/bin/sw_vers
page=$(/usr/sbin/sysctl -n hw.pagesize) ncpu=$(/usr/sbin/sysctl -n hw.ncpu)
os=$(/usr/bin/sw_vers -productName) ver=$(/usr/bin/sw_vers -productVersion)
[ "$page" = "$HOST_PAGESIZE" ] || fail "hw.pagesize $page, host $HOST_PAGESIZE"
want=$HOST_NCPU; [ "$want" -gt 255 ] && want=255
[ "$ncpu" = "$want" ] || fail "hw.ncpu $ncpu, host $HOST_NCPU"
[[ $ver =~ ^[0-9]+\.[0-9]+ ]] && [ -n "$os" ] || fail "sw_vers '$os' '$ver'"
pass "pagesize $page, ncpu $ncpu, $os $ver"
