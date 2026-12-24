# launchd as root accepts only callers with its own uid: can an ordinary user of the guest talk to it?
id
launchctl list 2>&1 | head -5
echo "list: ${PIPESTATUS[0]}"
launchctl getenv PATH; echo "getenv: $?"
ps ax -o pid,ppid,uid,command | grep '[l]aunchd'
exit 0
