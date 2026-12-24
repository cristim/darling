# launchd as root accepts only callers with its own uid: can an ordinary user of the guest talk to it?
# And what becomes of an application that open(1) starts as a launchd job (darling#834, #838)?
id
launchctl list 2>&1 | head -5
echo "list: ${PIPESTATUS[0]}"
launchctl getenv PATH; echo "getenv: $?"
ps ax -o pid,ppid,uid,command | grep '[l]aunchd'
for mode in 755 700; do
  d=$(mktemp -d /tmp/openjob.XXXXXX); chmod $mode $d; a=$d/Job$mode.app; o=/tmp/openjob-$mode.$$
  mkdir -p $a/Contents/MacOS
  printf '#!/bin/sh\n{ date; id; pwd; echo "$0"; ps -o pid,ppid,uid -p $$; env | sort; } > %s 2>&1\ntouch "%s/inside"\n' $o $d > $a/Contents/MacOS/Job; chmod 755 $a/Contents/MacOS/Job
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleExecutable</key><string>Job</string><key>CFBundleIdentifier</key><string>org.darlinghq.test.job%s</string><key>CFBundleName</key><string>Job%s</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>\n' $mode $mode > $a/Contents/Info.plist
  echo "== folder mode $mode"; date; STUB_VERBOSE=1 open $a; echo "open: $?"
  for i in 1 2 3 4 5 6 7 8 9 10; do [ -e $o ] && break; sleep 1; done
  echo "after $i s:"; cat $o 2>&1 | head -40; ls -la $d
  launchctl list 2>&1 | grep -i job
done
tail -20 /var/log/system.log 2>&1
exit 0
