#!/bin/sh
# Issue reports that a few guest commands decide. usage: checks.sh <issue>
ulimit -c 0
case $(pwd) in */before) echo "SKIP: runs in the after arm only"; exit 0 ;; esac
work="$HOME/issue-$1"
mkdir -p "$work"
cd "$work" || exit 2

# limited <seconds> <command>...: 124 if the command did not finish in time
limited() {
	limit=$1; shift
	"$@" &
	pid=$!
	waited=0
	while kill -0 "$pid" 2>/dev/null; do
		if [ "$waited" -ge "$limit" ]; then
			pkill -KILL -P "$pid" 2>/dev/null
			kill -KILL "$pid" 2>/dev/null
			return 124
		fi
		sleep 1
		waited=$((waited + 1))
	done
	wait "$pid"
}

# Reported failure: "man dyld" says "No manual entry", curl over https fails with an SSL error,
# nm and otool say "Failed to execute program" (they belong to Apple's Command Line Tools, so that
# part is printed only).
issue_636() {
	for tool in nm otool; do
		echo "== $tool (information only)"
		limited 20 $tool /usr/lib/libobjc.A.dylib > "$tool.out" 2>&1
		echo "status $?"
		head -5 "$tool.out"
	done
	echo "== man dyld"
	MANPAGER=cat PAGER=cat limited 30 man dyld > man.out 2>&1
	man_status=$?
	head -8 man.out
	echo "== curl https"
	limited 60 curl -sS -m 45 -o rudix.py https://raw.githubusercontent.com/rudix-mac/rpm/2015.10.20/rudix.py
	curl_status=$?
	echo "status $curl_status"
	case $curl_status in
	35|51|60) echo "RESULT 636: reproduced: curl https fails in TLS (status $curl_status)"; return 1 ;;
	esac
	if grep -q 'No manual entry' man.out; then
		echo "RESULT 636: reproduced: man dyld says 'No manual entry'; curl https status $curl_status"
		return 1
	fi
	if [ "$man_status" -eq 0 ] && [ -s man.out ] && [ "$curl_status" -eq 0 ]; then
		echo "RESULT 636: not reproduced: man dyld and curl https work; nm/otool need the Command Line Tools"
		return 0
	fi
	echo "RESULT 636: cannot tell: man status $man_status, curl status $curl_status, without a reported message"
}

# Reported failure: as a normal user, "sudo mkdir /usr/libexec/foo" says "Permission denied" (#637);
# installers then cannot create /Library/Developer/... (#1211) or symlinks in system frameworks (#1166).
issue_637() {
	id
	mkdir /usr/libexec/issue637 2>&1
	echo "without sudo: status $? (failing is expected, as on macOS)"
	rmdir /usr/libexec/issue637 2>/dev/null
	status=0
	verdict() { # <issue> <exit status> <output> <what>
		if [ "$2" -eq 0 ]; then echo "RESULT $1: not reproduced: $4 works on a fresh prefix"
		elif grep -q 'Permission denied' "$3"; then echo "RESULT $1: reproduced: $4: Permission denied"; status=1
		else echo "RESULT $1: cannot tell: $4 fails with another error"; fi
	}
	sudo mkdir /usr/libexec/issue637 > libexec.out 2>&1
	libexec=$?
	cat libexec.out
	verdict 637 $libexec libexec.out "sudo mkdir /usr/libexec/..."
	sudo mkdir -p /Library/Developer/issue1211 > developer.out 2>&1
	developer=$?
	cat developer.out
	verdict 1211 $developer developer.out "sudo mkdir /Library/Developer/..."
	framework=/System/Library/Frameworks/Automator.framework
	if [ -d "$framework" ]; then
		sudo ln -s /private/tmp "$framework/issue1166" > link.out 2>&1
		link=$?
		cat link.out
		verdict 1166 $link link.out "sudo ln -s in Automator.framework"
		[ "$link" -ne 0 ] || sudo rm -f "$framework/issue1166"
	else
		echo "RESULT 1166: cannot tell: no Automator.framework"
	fi
	[ "$libexec" -ne 0 ] || sudo rmdir /usr/libexec/issue637
	[ "$developer" -ne 0 ] || sudo rmdir /Library/Developer/issue1211
	return $status
}

# Reported failure: running commands in bash prints "Unimplemented mach trap (27)" and kills the shell.
issue_773() {
	cat > loop.sh <<'LOOP'
i=0
while [ $i -lt 200 ] && [ $SECONDS -lt 110 ]; do
	cat <(echo hi; BASHPID=$(bash -c 'echo ${PPID}'); echo $$ $BASHPID >&2; ls /proc/$BASHPID/fd >&2) >>cat.out
	cd /usr && cd - >/dev/null
	i=$((i + 1))
	echo $i > count
done
echo finished > finished
LOOP
	rm -f count finished cat.out
	# a flood of messages must not fill the disk
	(ulimit -f 4096; limited 130 /bin/bash loop.sh > loop.out 2>&1)
	status=$?
	count=$(cat count 2>/dev/null)
	echo "iterations=${count:-0} status=$status"
	if grep -q 'Unimplemented mach trap' loop.out cat.out; then
		echo "RESULT 773: reproduced: 'Unimplemented mach trap' after ${count:-0} iterations"
		grep 'Unimplemented' loop.out cat.out | head -3
		return 1
	fi
	tail -5 loop.out
	ran=$(grep -c '^hi$' cat.out)
	if [ -f finished ] && [ "$status" -eq 0 ] && [ "${count:-0}" -ge 50 ] && [ "$ran" -eq "$count" ]; then
		echo "RESULT 773: not reproduced: no message in $count iterations (the report is intermittent)"
		return 0
	fi
	echo "RESULT 773: cannot tell: status $status, ${count:-0} iterations, $ran with output, no mach trap message"
}

# Reported failure: names do not resolve (curl: "Resolving timed out", "nodename nor servname
# provided") while addresses work.
issue_976() {
	ls -l /etc/resolv.conf
	grep nameserver /etc/resolv.conf
	limited 40 curl -sS -m 30 -o /dev/null http://1.1.1.1/
	control=$?
	echo "by address (control): status $control"
	if [ "$control" -ne 0 ]; then echo "RESULT 976: cannot tell: no network even by address"; return 0; fi
	bad=0 good=0
	for url in http://ipinfo.io https://pypi.org/simple/flask/; do
		limited 40 curl -sS -m 30 -o /dev/null "$url" 2> curl.err
		status=$?
		echo "$url: status $status"
		cat curl.err
		if [ "$status" -eq 0 ]; then good=$((good + 1))
		elif [ "$status" -eq 6 ] || grep -qi 'resolv' curl.err; then bad=$((bad + 1)); fi
	done
	if [ "$bad" -gt 0 ]; then echo "RESULT 976: reproduced: $bad of 2 host names did not resolve, an address works"; return 1; fi
	if [ "$good" -eq 2 ]; then echo "RESULT 976: not reproduced: curl resolves and fetches by host name"; return 0; fi
	echo "RESULT 976: cannot tell: curl failed, but not at name resolution"
}

# Reported failure: a normal user cannot create files in /private/tmp: xcrun says "Permission denied",
# installer says "Cannot create temporary directory for scripts" (#1458, #1656).
issue_1458() {
	ls -ld /private/tmp /tmp
	bad=0
	directory=$(mktemp -d /tmp/installerXXXXXX 2> mktemp.err) || bad=1
	file=$(mktemp /private/tmp/xcrun_db-XXXXXX 2>> mktemp.err) || bad=1
	cat mktemp.err
	[ -z "$directory" ] || rmdir "$directory"
	[ -z "$file" ] || rm -f "$file"
	if [ "$bad" -eq 0 ]; then
		echo "RESULT 1458: not reproduced: the user can create files in /private/tmp"
		echo "RESULT 1656: not reproduced: mkdtemp /tmp/installerXXXXXX works (see also the package installs)"
		return 0
	fi
	if grep -q 'Permission denied' mktemp.err; then
		echo "RESULT 1458: reproduced: Permission denied in /private/tmp"
		echo "RESULT 1656: reproduced: mkdtemp /tmp/installerXXXXXX: Permission denied"
		return 1
	fi
	echo "RESULT 1458: cannot tell: mktemp fails with another error"
	echo "RESULT 1656: cannot tell: mktemp fails with another error"
}

# Reported failure: the header <AVFAudio/AVFAudio.h> is not found because Versions/Current is missing
# in AVFAudio.framework (the reporter found the same in Kernel.framework).
issue_1773() {
	bad=0 audio=0
	for framework in /System/Library/Frameworks/AVFAudio.framework \
		/System/Library/Frameworks/AVFoundation.framework/Versions/A/Frameworks/AVFAudio.framework \
		/System/Library/Frameworks/Kernel.framework; do
		[ -d "$framework" ] || { echo "absent: $framework"; continue; }
		case $framework in */AVFAudio.framework) audio=$((audio + 1)) ;; esac
		echo "== $framework"
		ls -l "$framework" "$framework/Versions"
		if [ -d "$framework/Versions" ] && [ ! -e "$framework/Versions/Current" ]; then
			echo "no Versions/Current in $framework"
			bad=$((bad + 1))
		fi
	done
	if [ "$bad" -gt 0 ]; then echo "RESULT 1773: reproduced: $bad framework(s) without Versions/Current"; return 1; fi
	if [ "$audio" -eq 0 ]; then echo "RESULT 1773: cannot tell: AVFAudio.framework is not installed"; return 0; fi
	echo "RESULT 1773: not reproduced: Versions/Current exists in AVFAudio.framework"
}

# Reported failure: "security create-keychain" prints a DARLING CRYPTO STUB line and hangs, leaving
# empty files.
issue_1756() {
	command -v security >/dev/null || { echo "RESULT 1756: cannot tell: no security tool"; return 0; }
	limited 60 security create-keychain -p password build-issue1756.keychain > security.out 2>&1
	status=$?
	cat security.out
	ls -l "$HOME/Library/Keychains"
	size=0
	for file in "$HOME"/Library/Keychains/build-issue1756.keychain*; do
		[ -f "$file" ] && [ -s "$file" ] && size=$(wc -c < "$file")
	done
	if grep -q 'CRYPTO STUB' security.out || [ "$status" -eq 124 ]; then
		echo "RESULT 1756: reproduced: status $status (124 = hung), keychain size $size"
		return 1
	fi
	if [ "$status" -eq 0 ] && [ "$size" -gt 0 ]; then
		echo "RESULT 1756: not reproduced: keychain created, $size bytes"
		return 0
	fi
	if [ "$status" -eq 0 ]; then echo "RESULT 1756: reproduced: success is reported but the keychain is empty"; return 1; fi
	echo "RESULT 1756: cannot tell: another error, status $status"
}

# Reported failure: cp of a large tree stops growing at about 235 MiB.
issue_1734() {
	rm -rf source copy
	mkdir -p source/small || return 0
	i=0
	while [ $i -lt 30 ]; do
		dd if=/dev/zero of="source/big$i" bs=1048576 count=16 2>/dev/null || break
		i=$((i + 1))
	done
	j=0
	while [ $j -lt 2000 ]; do
		d=$((j / 100))
		[ -d "source/small/$d" ] || mkdir "source/small/$d"
		echo "file $j" > "source/small/$d/f$j"
		j=$((j + 1))
		[ $SECONDS -lt 60 ] 2>/dev/null || break
	done
	want_files=$(find source -type f | wc -l)
	want_kb=$(du -sk source | cut -f1)
	echo "source: $want_files files, $want_kb KiB"
	cp -R source copy > cp.out 2>&1 &
	pid=$!
	last=-1 same=0 waited=0 verdict=
	while kill -0 $pid 2>/dev/null; do
		sleep 5
		waited=$((waited + 5))
		now=$(du -sk copy 2>/dev/null | cut -f1)
		if [ "$now" = "$last" ]; then same=$((same + 5)); else same=0; fi
		last=$now
		if [ $same -ge 45 ]; then verdict=stalled; break; fi
		if [ $waited -ge 120 ]; then verdict=slow; break; fi
	done
	status=0
	if [ -n "$verdict" ]; then kill -KILL $pid 2>/dev/null; else wait $pid; status=$?; fi
	got_files=$(find copy -type f | wc -l)
	got_kb=$(du -sk copy | cut -f1)
	echo "copy: $got_files files, $got_kb KiB, status $status, ${verdict:-finished}"
	head -5 cp.out
	rm -rf source copy
	if [ "$want_kb" -lt 300000 ]; then echo "RESULT 1734: cannot tell: only $want_kb KiB of source could be made"; return 0; fi
	if [ "$verdict" = stalled ] && [ "${got_kb:-0}" -ge 100000 ] && [ "$got_kb" -lt "$want_kb" ]; then
		echo "RESULT 1734: reproduced: cp stopped growing at $got_kb of $want_kb KiB"
		return 1
	fi
	if [ -z "$verdict" ] && [ "$status" -eq 0 ] && [ "$got_files" -eq "$want_files" ]; then
		echo "RESULT 1734: not reproduced: copied $want_files files, $want_kb KiB"
		return 0
	fi
	echo "RESULT 1734: cannot tell: ${verdict:-finished}, status $status, $got_files of $want_files files, $got_kb KiB"
}

case $1 in
636|637|773|976|1458|1734|1756|1773) "issue_$1" ;;
*) echo "unknown issue $1"; exit 2 ;;
esac
