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
need /usr/sbin/netstat /usr/bin/python
/usr/bin/python -c 'import socket,time
s=socket.socket(); s.bind(("127.0.0.1",0)); s.listen(1)
open("port","w").write("%d\n"%s.getsockname()[1]); time.sleep(20)' &
p=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -s port ] && break; sleep 1; done
out=$(/usr/sbin/netstat -an -p tcp 2>&1); rc=$?
kill $p 2>/dev/null
echo "$out"
port=$(cat port 2>/dev/null)
[ $rc = 0 ] && [ -n "$port" ] || fail "netstat exit $rc, port '$port'"
echo "$out" | grep -E "127\.0\.0\.1\.$port .*LISTEN" > /dev/null || fail "no LISTEN line for 127.0.0.1.$port"
pass "listening socket $port shown"
