#!/bin/bash
# What does launchd do on the nightly when the host sends it SIGTERM?
set -u
here=$(dirname "$(realpath "$0")"); export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends ca-certificates curl jq xz-utils procps psmisc xdg-user-dirs libstdc++6 libegl1 libgl1 libglu1-mesa libx11-6 libxcursor1 libxext6 libxi6 libxrandr2 libxkbfile1 libxkbcommon0 libwayland-client0 libwayland-cursor0 libcairo2 libfontconfig1 libfreetype6 libgif7 libjpeg-turbo8 libpng16-16t64 libtiff6 libpulse0 libavcodec62 libavformat62 libavutil60 libswresample6 libswscale9 libdbus-1-3 libfuse2t64 fuse3 libvulkan1 libllvm21 libgbm1 ocl-icd-libopencl1 >/dev/null
mkdir -p /b; c=$(uname -m); c=${c/aarch64/arm64}; bash $here/prepare.sh nightly /b; bash $here/prepare.sh fetch /b macho host-$c
useradd -m tester; chown tester /prefix
d() { timeout -k 5 "$1" runuser -u tester -- env DPREFIX=/prefix/p PATH="$PATH:/opt/darling/bin" darling "${@:2}" < /dev/null; }
tree() { ps -eo pid,ppid,user,stat,etimes,args --forest | grep -vE 'ps -eo|grep' | tail -n +2 | cut -c1-150 | grep -A60 darlingserver; }
now() { date +%s.%N; }
d 300 shell true || { echo "no boot"; exit 1; }
cp $here/job.plist /prefix/job.plist; chmod 644 /prefix/job.plist
d 60 shell sh -c 'sudo mkdir -p /Library/LaunchDaemons; sudo cp /Volumes/SystemRoot/prefix/job.plist /Library/LaunchDaemons/org.darlinghq.test.shutdown.plist; sudo chown root:wheel /Library/LaunchDaemons/*.plist; sudo launchctl load /Library/LaunchDaemons/org.darlinghq.test.shutdown.plist; sleep 3; sudo launchctl list | grep darlinghq; cat /private/var/tmp/job.log'
run() { # <name> <seconds to wait>
	echo "########## $1"; : ; server=$(pgrep -u tester -o darlingserver); init=$(pgrep -P $server | head -1); echo "server $server init $init: $(tr '\0' ' ' < /proc/$init/cmdline)"; grep -E 'SigBlk|SigIgn|SigCgt|ShdPnd|NSpid' /proc/$init/status; tree
	s=$(now); runuser -u tester -- kill -TERM $init; for i in $(seq $(($2 * 10))); do [ -d /proc/$init ] || break; [ $i = 20 ] && { echo "-- after 2 s"; tree; }; sleep 0.1; done
	[ -d /proc/$init ] && echo "launchd still there after $2 s" || echo "launchd gone after $(echo "$(now) - $s" | awk '{print $1-$3}') s"
	sleep 1; tree; echo "-- job log"; find /prefix/p /prefix/p.workdir -name job.log 2>/dev/null -exec sh -c 'echo $1; cat $1' _ {} \;
	s=$(now); d 60 shutdown; echo "darling shutdown: $? after $(echo "$(now) - $s" | awk '{print $1-$3}') s"; pgrep -u tester -a
}
run "idle shell, one job with a TERM trap" 45
d 120 shell true; echo "second boot: $?"; sleep 3
( d 100 shell sh -c "trap 'echo shellTERM >> /private/var/tmp/job.log; exit 0' TERM; while :; do sleep 1; done"; echo "shell session ended: $?" ) & sleep 5
run "with an open shell session" 45
wait; exit 0
