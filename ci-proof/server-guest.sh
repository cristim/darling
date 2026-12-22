#!/usr/bin/env bash
# Guest proof of darlingserver#276 and #287 (both in one server) on a nightly.
#   server-guest.sh ldd <built files>           every host program resolves in this container
#   server-guest.sh all <built files> <logs>    run the three arms, then the report
#   server-guest.sh report <logs>               fail unless <logs>/results.tsv holds exactly the proof
# "all" empties var/run of its prefixes through a link on purpose: only in a throwaway container.
set -euo pipefail
ulimit -c 0

root=/opt/darling
libexec=$root/libexec/darling
exit_line='darlingserver exited with status 1 before shellspawn started in the container'
reject_line='PID [0-9]+ \(.*\) is from another build than this darlingserver \(call 0x00000001\); it is killed, and the server exits because it is launchd\. Rebuild all of Darling from one source$'

die() { echo "server-guest: $*" >&2; exit 1; }

check_ldd() { # <built files>
	local resolved
	chmod +x "$1/darlingserver" "$1/mldr"
	resolved=$(ldd "$1/darlingserver" "$1/mldr" 2>&1) || die "ldd failed: $resolved"
	echo "$resolved"
	[[ $resolved != *"not found"* && $resolved != *"not a dynamic"* ]] || die "the built host programs do not run in this container"
}

record() { # <check> <mark> [note]
	printf '%s\t%s\t%s\t%s\n' "$arm" "$1" "$2" "${3:-}" | tee -a "$logs/results.tsv"
}

guest() { # <seconds> <darling arguments>...
	local seconds=$1
	shift
	timeout -k 10 "$seconds" runuser -u tester -- env DPREFIX="$prefix" PATH="$PATH:$root/bin" darling "$@" < /dev/null
}

# nothing of the container may outlive an arm: the next one replaces the programs
stop() {
	guest 60 shutdown >> "$logs/$arm/shutdown.log" 2>&1 || :
	pkill -KILL -u tester || :
	pkill -KILL -x darlingserver || :
	sleep 1
}

server_log() { # <name>: keeps the prefix's dserver.log with the logs
	cp "$prefix/private/var/log/dserver.log" "$logs/$arm/$1" 2>/dev/null || : > "$logs/$arm/$1"
}

guest_script() { # <name> <seconds>, the script on stdin
	local rc=0
	cat > "/work/checks/$1.sh"
	chmod a+r "/work/checks/$1.sh"
	guest "$2" shell sh "/Volumes/SystemRoot/work/checks/$1.sh" > "$logs/$arm/$1.log" 2>&1 || rc=$?
	if ((rc == 0)) && grep -qx "MARK $1" "$logs/$arm/$1.log"; then
		record "$1" pass
	else
		record "$1" fail "exit $rc"
	fi
}

# a zombie is gone too: what is killed stays one until PID 1 reaps it
alive() {
	ps -eo stat=,user=,comm= |
		awk '$1 !~ /^Z/ && ($2 == "tester" || $3 == "darlingserver") { found = 1 } END { exit !found }'
}

gone() {
	local n
	for ((n = 0; n < 30; n++)); do
		alive || return 0
		sleep 1
	done
	ps -eo pid,user,args
	return 1
}

run_checks() {
	local rc=0
	prefix=/prefix/$arm
	mkdir -p "$logs/$arm"
	if ! guest 300 shell true > "$logs/$arm/boot.log" 2>&1; then
		record boot fail
		server_log dserver.log
		stop
		return
	fi
	record boot pass

	guest 60 shell /bin/echo server-guest-echo > "$logs/$arm/command.log" 2>&1 || rc=$?
	if ((rc == 0)) && grep -qx server-guest-echo "$logs/$arm/command.log"; then
		record command pass
	else
		record command fail "exit $rc"
	fi

	# the prefixes are thrown away with the container, so the scripts leave their files
	guest_script script 120 <<-'END'
		set -e
		sum=0
		for i in 1 2 3 4 5; do sum=$((sum + i)); done
		f=/tmp/server-guest.$$
		echo "$sum" > "$f"
		test "$(cat "$f")" = 15
		echo "MARK script"
	END
	guest_script forkexec 120 <<-'END'
		set -e
		test "$(/bin/sh -c 'exec /bin/echo child')" = child
		(exit 7) && exit 1 || test $? -eq 7
		test "$(/bin/sh -c 'echo $$')" != "$$"
		echo "MARK forkexec"
	END
	# parallel processes with pipes, and Mach IPC with launchd
	guest_script multiproc 180 <<-'END'
		set -e
		d=$(mktemp -d /tmp/server-guest.XXXXXX)
		for i in 1 2 3 4 5 6 7 8; do /bin/sh -c "echo $i | /bin/cat" > "$d/$i" & done
		wait
		test "$(cat "$d"/[1-8] | sort -n | tr '\n' ' ')" = "1 2 3 4 5 6 7 8 "
		launchctl list > "$d/list"
		test -s "$d/list"
		echo "MARK multiproc"
	END

	# only the new build ships it; "ps" asks the server for its processes, so it speaks the same RPC table
	if [[ $arm == after ]]; then
		rc=0
		timeout -k 10 60 runuser -u tester -- env DPREFIX="$prefix" "$root/bin/dserverdbg" ps > "$logs/$arm/dserverdbg.log" 2>&1 || rc=$?
		if ((rc == 0)) && grep -qE '^pid [0-9]+ - [0-9]+ ports$' "$logs/$arm/dserverdbg.log"; then
			record dserverdbg pass
		else
			record dserverdbg fail "exit $rc"
		fi
	fi

	if guest 60 shutdown > "$logs/$arm/shutdown.log" 2>&1 && gone >> "$logs/$arm/shutdown.log"; then
		record shutdown pass
	else
		record shutdown fail
	fi
	stop
	server_log dserver.log
	if grep -q 'is from another build' "$logs/$arm/dserver.log"; then
		record no-rejection fail "the server rejected a guest program"
	else
		record no-rejection pass
	fi
}

# darlingserver#276: var/run of the prefix is a link to a directory of sentinel files, which
# the next server start must keep. "bug" is a lost sentinel.
victim() {
	local dir=/work/victim-$arm run rc=0
	prefix=/prefix/$arm-victim
	mkdir "$dir" "$dir/sub"
	echo keep > "$dir/sentinel"
	echo keep > "$dir/sub/sentinel"
	chown -R tester "$dir"

	if ! guest 300 shell /usr/bin/true > "$logs/$arm/victim-first.log" 2>&1; then
		record server-276 none "the first boot failed"
		stop
		return
	fi
	stop
	run=$prefix/private/var/run
	if [[ ! -d $run || -L $run ]]; then
		record server-276 none "no plain var/run in the prefix"
		return
	fi
	mv "$run" "$run.saved"
	ln -s "$dir" "$run"
	# this boot may fail with var/run linked away: what counts is what happened to the files
	guest 120 shell /usr/bin/true > "$logs/$arm/victim-second.log" 2>&1 || rc=$?
	stop
	server_log victim-dserver.log
	if [[ ! -f $dir/sentinel || ! -f $dir/sub/sentinel ]]; then
		record server-276 bug "sentinel files deleted, boot exit $rc"
	elif grep -q 'Not emptying all of /var/run' "$logs/$arm/victim-second.log"; then
		record server-276 ok "sentinel files kept, boot exit $rc"
	else
		record server-276 none "files kept but the server never said it skipped var/run, boot exit $rc"
	fi
}

# darlingserver#287: the new server with the nightly's guest side must say so and exit
mismatch() {
	local rc=0 missing=
	prefix=/prefix/$arm
	mkdir -p "$logs/$arm"
	guest 300 shell /usr/bin/true > "$logs/$arm/boot.log" 2>&1 || rc=$?
	stop
	server_log dserver.log
	((rc == 1)) || missing+=" exit $rc, not 1;"
	grep -qxF "$exit_line" "$logs/$arm/boot.log" || missing+=" no exit status line from darling;"
	grep -qE "$reject_line" "$logs/$arm/dserver.log" || missing+=" no rejection line in dserver.log;"
	if [[ -z $missing ]]; then
		record server-287 ok "darling exit 1, rejection logged"
	else
		record server-287 none "$missing"
	fi
}

replace() { # <new file> <installed file>
	[[ -f $2 ]] || die "not in the nightly: $2"
	! cmp -s "$1" "$2" || die "the build equals the nightly's $2"
	# into the existing file, which keeps its owner and mode
	cp "$1" "$2"
}

expected() {
	local arm check
	for arm in before after; do
		for check in boot command script forkexec multiproc shutdown no-rejection; do
			echo "$arm $check pass"
		done
	done
	echo "after dserverdbg pass"
	echo "before server-276 bug"
	echo "after server-276 ok"
	echo "mismatch server-287 ok"
}

report() { # <logs>
	[[ -f $1/results.tsv ]] || die "no results"
	{
		echo "### darlingserver guest proof, $(uname -m)"
		echo
		echo '| arm | check | wanted | got | verdict | note |'
		echo '|---|---|---|---|---|---|'
		awk -F '\t' '
			NR == FNR { split($0, e, " "); order[++n] = e[1] SUBSEP e[2]; want[e[1], e[2]] = e[3]; next }
			{ k = $1 SUBSEP $2; rows[k]++; got[k] = $3; note[k] = $4; if (!(k in want)) bad = 1 }
			END {
				for (i = 1; i <= n; i++) {
					k = order[i]; split(k, p, SUBSEP)
					ok = rows[k] == 1 && got[k] == want[k]
					if (!ok) bad = 1
					printf "| %s | %s | %s | %s | %s | %s |\n", p[1], p[2], want[k], (k in got ? got[k] : "missing"), (ok ? "as wanted" : "FAIL"), note[k]
				}
				exit bad
			}' <(expected) "$1/results.tsv"
	} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
}

all() { # <built files> <logs>
	[[ -f /.dockerenv ]] || die "not in a container"
	local new
	new=$(realpath "$1")
	mkdir -p "$2" /work/checks /work/cwd
	chown tester /work/cwd
	logs=$(realpath "$2")
	chmod a+rx /work /work/checks
	cd /work/cwd

	arm=before
	run_checks
	victim

	arm=mismatch
	replace "$new/darlingserver" "$root/bin/darlingserver"
	mismatch

	arm=after
	replace "$new/mldr" "$libexec/usr/libexec/darling/mldr"
	replace "$new/mldr" "$libexec/bin/mldr"
	replace "$new/dyld" "$libexec/usr/lib/dyld"
	replace "$new/libsystem_kernel.dylib" "$libexec/usr/lib/system/libsystem_kernel.dylib"
	# setuid root, as its own install rule has it
	install -m 4755 "$new/dserverdbg" "$root/bin/dserverdbg"
	run_checks
	victim

	report "$logs"
}

case ${1:-} in
ldd) check_ldd "$2" ;;
all) all "$2" "$3" ;;
report) report "$2" ;;
*) die "unknown command: ${1:-}" ;;
esac
