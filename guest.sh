#!/usr/bin/env bash
# usage, as root in the container of the workflow: guest.sh link|run
set -euo pipefail
ulimit -c 0
root=/opt/darling/libexec/darling
work=/work
seconds=90

link() {
	local framework object name
	mkdir -p "$work/bin" "$work/frameworks" logs
	for framework in SwiftUI CoreTransferable; do
		framework=$(find in -type d -name "$framework.framework" | head -n 1)
		cp -R "$framework" "$work/frameworks/"
	done
	sha256sum "$work"/frameworks/*/Versions/A/* 2>/dev/null | tee logs/frameworks.txt || true
	# Applications name their application class in Info.plist.
	printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
		'<plist version="1.0"><dict><key>NSPrincipalClass</key><string>NSApplication</string></dict></plist>' > "$work/Info.plist"
	local fw=$root/System/Library/Frameworks
	for object in $(find in -name '*.o' | sort); do
		name=$(basename "$object" .o)
		if ld64.lld -arch arm64 -platform_version macos 26.0 26.0 -syslibroot "$root" -o "$work/bin/$name" "$object" \
			-F "$work/frameworks" -F "$fw" -L "$root/usr/lib/swift" -L "$root/usr/lib" \
			"$root/usr/lib/libSystem.B.dylib" "$root/usr/lib/libobjc.A.dylib" "$root/usr/lib/swift/libswiftCore.dylib" \
			-framework SwiftUI -framework AppKit -framework Foundation -framework Combine \
			-undefined dynamic_lookup -sectcreate __TEXT __info_plist "$work/Info.plist" > "logs/link-$name.log" 2>&1
		then echo "linked: $name"
		else echo "NOT LINKED: $name"; grep -m 5 'error' "logs/link-$name.log" || true; rm -f "$work/bin/$name"; fi
	done
	chmod -R a+rX "$work"; chmod a+rx "$work"/bin/*
	[[ -n $(ls "$work/bin") ]]
}

guest() { # <seconds> <darling arguments>...
	local limit=$1; shift
	timeout -k 10 "$limit" runuser -u tester -- env DPREFIX=/prefix/p PATH="$PATH:/opt/darling/bin" darling "$@" < /dev/null
}

start() { guest 300 shell true >> logs/00-boot.log 2>&1; }
stop() { guest 60 shutdown >> logs/00-boot.log 2>&1 || true; pkill -KILL -u tester -x mldr || true; pkill -KILL -u tester darlingserver || true; }

run() {
	local display=200 program args label log rc began took status driver bad=0
	[[ ! -e /tmp/.X$display-lock ]]
	Xvfb ":$display" -screen 0 1600x1000x24 -ac -nolisten tcp > logs/00-xvfb.log 2>&1 &
	sleep 2
	mkdir -p "$work/cwd"; chown tester "$work/cwd"
	start || { echo "Darling did not start"; tail -20 logs/00-boot.log; exit 1; }
	while read -r program args <&3; do
		label=$program${args:+-${args// /-}}
		log=$PWD/logs/$label.log
		if [[ ! -f $work/bin/$program ]]; then
			status=not-built took=0
		else
			: > "$log"; driver=
			if [[ -f drive-$program.sh ]]; then bash "drive-$program.sh" ":$display" "$log" > "$log.drive" 2>&1 & driver=$!; fi
			rc=0 began=$SECONDS
			# shellcheck disable=SC2086
			(cd "$work/cwd" && guest "$seconds" shell env -u WAYLAND_DISPLAY DISPLAY=":$display" DARLING_APPKIT_BACKEND=x11 \
				"DYLD_FRAMEWORK_PATH=/Volumes/SystemRoot$work/frameworks" "/Volumes/SystemRoot$work/bin/$program" $args) > "$log" 2>&1 || rc=$?
			took=$((SECONDS - began))
			[[ -z $driver ]] || { kill "$driver" 2>/dev/null || true; wait "$driver" 2>/dev/null || true; }
			if ((rc == 0)); then status=pass
			elif ((rc == 124 || rc == 137)) && ((took >= seconds)); then status=timeout; stop; start || true
			else status="fail-$rc"; fi
			! grep -aq '^FAIL' "$log" || status+=" with FAIL lines"
		fi
		[[ $status == pass ]] || bad=1
		printf '%s\t%s\t%s\n' "$label" "$took" "$status" | tee -a logs/results.tsv
		[[ $status == pass || ! -f $log ]] || grep -a '^FAIL\|Symbol not found\|Library not loaded\|fatal error\|Terminating' "$log" | head -4 | cut -c1-300 | sed 's/^/    /' || true
	done 3< cases.txt
	stop
	return $bad
}

"${1:?usage: guest.sh link|run}"
