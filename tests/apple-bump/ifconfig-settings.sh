#!/bin/sh
# ifconfig reports settings that the kernel doesn't have, and lists the interfaces without warnings
set -u
ulimit -c 0
bad=0
for s in lqm linkcongested lowpowerwake inbandwakepacket; do
	out=$(/sbin/ifconfig lo $s 2>&1 < /dev/null); rc=$?
	echo "### ifconfig lo $s (exit $rc): $out"
	[ $rc = 1 ] && [ -n "$out" ] || { echo "FAIL: want exit 1 and a message"; bad=1; }
done
out=$(/sbin/ifconfig lo 2>/tmp/ics.err); rc=$?
echo "$out"; cat /tmp/ics.err
[ $rc = 0 ] && case $out in *LOOPBACK*) true ;; *) false ;; esac || { echo "FAIL: ifconfig lo"; bad=1; }
[ ! -s /tmp/ics.err ] || { echo "FAIL: warnings above"; bad=1; }
[ $bad = 0 ] && echo 'RESULT PASS' || echo 'RESULT FAIL'
exit $bad
