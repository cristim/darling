#!/bin/sh
# darling#4567, guest check of no regression: a guest still boots with the changed launchctl, its bootstrap goes on past
# the boot cleanup, and "launchctl list" works. It passes without the change too. It does not show what the change
# fixes (no deleting through a mount whose unmount failed), which the host test tests/launchd/empty_dir.c does; and it
# does not see the cleanup delete anything, as a test gets one boot of a new prefix.
# Exit 0: works, 1: broken, 2: setup failed.
result() { echo "MARK boot-completes $1"; [ "$1" = ok ] && exit 0; exit 1; }
[ -x /bin/launchctl ] || { echo "setup: no /bin/launchctl"; echo "MARK boot-completes setup"; exit 2; }

list=$(launchctl list 2>&1) || { echo "failed: launchctl list: $list"; result bug; }
echo "$list"
status=ok
# jobs that "launchctl load" of the daemons starts, after the cleanup
for label in org.darlinghq.shellspawn com.apple.notifyd; do
	echo "$list" | grep -q "[[:space:]]$label\$" || { echo "failed: $label is not listed"; status=bug; }
done
# "launchctl bootstrap" creates this file after the cleanup
[ -e /private/var/run/utmpx ] || { echo "failed: no /private/var/run/utmpx"; status=bug; }
result $status
