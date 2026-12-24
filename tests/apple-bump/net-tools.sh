#!/bin/sh
# ifconfig and netstat in every mode that works without a network: none may crash, and the loopback interface is shown.
# The whole output is printed, to compare it between versions.
set -u
ulimit -c 0
bad=0
run() {
	out=$("$@" 2>&1 < /dev/null); rc=$?
	echo "### $* (exit $rc)"
	echo "$out" | head -60
	if [ $rc -ge 128 ]; then echo "FAIL: $* crashed"; bad=1; fi
}
has() { case $out in *"$1"*) ;; *) echo "FAIL: no '$1' above"; bad=1 ;; esac; }
run /sbin/ifconfig -a
has 'inet 127.0.0.1 netmask 0xff000000'
run /sbin/ifconfig lo0
has 'LOOPBACK'
has 'mtu '
run /sbin/ifconfig -l
has lo0
run /sbin/ifconfig -v lo0
run /sbin/ifconfig -L lo0
run /sbin/ifconfig nosuch0
[ $rc -ne 0 ] || { echo 'FAIL: an unknown interface gives no error'; bad=1; }
for a in -an '-an -f inet' '-an -f unix' -i -in '-I lo0' -b '-ib -I lo0' -r -rn -s '-s -p tcp' '-s -p udp' '-s -p ip' \
	'-s -p icmp' '-s -p igmp' '-s -p ip6' -m -g -gn -B '-an -v' '-p mptcp'; do
	run /usr/sbin/netstat $a
done
run /usr/sbin/netstat -p nosuch
[ $bad = 0 ] && echo 'RESULT PASS' || echo 'RESULT FAIL'
exit $bad
