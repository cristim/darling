# The launchctl commands which use launchd's socket, for an ordinary user of the guest (darling#766).
id -u
[ "$(id -u)" != 0 ] || { echo 'FAIL: must not run as root'; exit 1; }
here=$(cd "$(dirname "$0")" && pwd); failed=0; l=org.darlinghq.test.socket.$$; o=/tmp/$l
try() { "$@"; s=$?; echo "$* -> $s"; [ $s = 0 ] || failed=1; }
try launchctl setenv DARLING_SOCKET_TEST yes
v=$(launchctl getenv DARLING_SOCKET_TEST); echo "getenv: $v"; [ "$v" = yes ] || failed=1
try launchctl unsetenv DARLING_SOCKET_TEST
try launchctl submit -l $l -- /bin/sh -c "id > $o; sleep 60"
for i in 1 2 3 4 5 6 7 8 9 10; do [ -s $o ] && break; sleep 1; done
cat $o || failed=1
try launchctl list $l
try launchctl remove $l
rm -f $o
echo "failed: $failed"; exit $failed
