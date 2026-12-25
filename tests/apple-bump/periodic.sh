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
# The jobs go through sudo; as an ordinary user this cannot show that it changes the user.
[ -x /usr/sbin/periodic ] || fail "periodic is not executable"
for f in daily weekly monthly; do [ -x /etc/periodic/$f/999.local ] || fail "$f/999.local is not executable"; done
mkdir jobs && printf '#!/bin/sh\necho ran-as $(id -u)\n' > jobs/100.yes && printf '#!/bin/sh\necho must-not-run\n' > jobs/200.no && chmod 755 jobs/100.yes && chmod 644 jobs/200.no || fail "setup"
out=$(/usr/sbin/periodic "$W/jobs" 2>&1); rc=$?
echo "$out"
[ $rc = 0 ] && echo "$out" | grep -q "^ran-as $(id -u)\$" || fail "exit $rc, the job did not run"
! echo "$out" | grep -q must-not-run || fail "ran a file that is not executable"
pass "job ran as uid $(id -u)"
