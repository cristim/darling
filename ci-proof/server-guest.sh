#!/usr/bin/env bash
# Guest proof, on a nightly in copy mode, of who deletes through a mount below the prefix's
# private/var/run and private/tmp: darlingserver (#276) or launchctl (darling#4567).
#   server-guest.sh ldd <built files>           darlingserver resolves in this container
#   server-guest.sh all <built files> <logs>    run the three arms, then the report
#   server-guest.sh report <logs>               fail unless <logs>/results.tsv holds exactly the proof
# "all" lets old programs delete the files of mounted directories on purpose: only in a throwaway container.
set -euo pipefail
ulimit -c 0

root=/opt/darling
libexec=$root/libexec/darling
skip_line='Not emptying all of /var/run in the prefix (1 skipped): Invalid cross-device link'

die() { echo "server-guest: $*" >&2; exit 1; }

check_ldd() { # <built files>
	local resolved
	chmod +x "$1/darlingserver"
	resolved=$(ldd "$1/darlingserver" 2>&1) || die "ldd failed: $resolved"
	echo "$resolved"
	[[ $resolved != *"not found"* && $resolved != *"not a dynamic"* ]] || die "the built host programs do not run in this container"
}

record() { # <check> <mark> [note]
	printf '%s\t%s\t%s\t%s\n' "$arm" "$1" "$2" "${3:-}" | tee -a "$logs/results.tsv"
}

guest() { # <seconds> <darling arguments>...
	local seconds=$1
	shift
	timeout -k 10 "$seconds" runuser -u tester -- env DARLING_NOOVERLAYFS=1 DPREFIX="$prefix" PATH="$PATH:$root/bin" darling "$@" < /dev/null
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

none() { # <note>: the arm proves nothing
	record var-run none "$1"
	record tmp none "$1"
}

# a mounted directory of sentinel files that the guest's user owns
sentinels() { # <directory> <mount point>
	mkdir "$1" "$2"
	# its own filesystem: launchctl tells a mount by the device number
	mount -t tmpfs -o size=1m tmpfs "$1"
	mkdir "$1/sub"
	echo keep > "$1/sentinel"
	echo keep > "$1/sub/sentinel"
	chown -R tester "$1"
	mount --bind "$1" "$2"
}

lost() { # <directory>
	[[ ! -f $1/sentinel || ! -f $1/sub/sentinel ]]
}

# boots the mounted prefix and records who kept what
mounted_boot() { # <server: nightly|new>
	local rc=0 dir=/work/victim-$arm check
	guest 600 shell /usr/bin/true > "$logs/$arm/second.log" 2>&1 || rc=$?
	stop
	gone >> "$logs/$arm/shutdown.log" || { none "processes left after the second boot"; return; }
	server_log dserver.log
	ls -lR "$dir-run" "$dir-tmp" > "$logs/$arm/sentinels.log"
	((rc == 0)) || { none "the second boot failed, exit $rc"; return; }
	[[ ! -e $prefix/private/tmp/canary ]] || { none "launchctl did not empty /tmp"; return; }

	if [[ $1 == new ]] && ! grep -qxF "$skip_line" "$logs/$arm/second.log"; then
		none "the new server did not say it skipped the mount"
		return
	fi
	if [[ $1 == nightly ]] && grep -q 'Not emptying all of /var/run' "$logs/$arm/second.log"; then
		none "the nightly server said it skipped something"
		return
	fi
	for check in var-run tmp; do
		if lost "$dir-${check#var-}"; then
			record "$check" bug "sentinel files deleted"
		else
			record "$check" ok "sentinel files kept"
		fi
	done
}

# one prefix, booted once to set it up and once more with the sentinel directories mounted in it
mount_arm() { # <arm> <server: nightly|new> <launchctl: nightly|new>
	arm=$1
	prefix=/prefix/$arm
	local dir=/work/victim-$arm run tmp
	run=$prefix/private/var/run tmp=$prefix/private/tmp
	mkdir -p "$logs/$arm"
	# into the existing files, which keep their owner and mode
	if ! cp "$bins/darlingserver.$2" "$root/bin/darlingserver" || ! cp "$bins/launchctl.$3" "$libexec/bin/launchctl"; then
		none "a program could not be replaced"
		return
	fi

	if ! guest 600 shell /usr/bin/true > "$logs/$arm/first.log" 2>&1; then
		none "the first boot failed"
		stop
		return
	fi
	stop
	gone >> "$logs/$arm/shutdown.log" || { none "processes left after the first boot"; return; }
	# what the guest calls /var/run and /tmp
	if [[ ! -d $run || -L $run || ! $prefix/var/run -ef $run || ! -d $tmp || -L $tmp || ! $prefix/tmp -ef $tmp ]]; then
		none "var/run or tmp of the prefix is not where the guest looks"
		return
	fi
	# copy mode puts the install tree's files into the prefix itself
	cmp -s "$libexec/bin/launchctl" "$prefix/bin/launchctl" || { none "the prefix has another launchctl"; return; }

	sentinels "$dir-run" "$run/mounted"
	sentinels "$dir-tmp" "$tmp/mounted"
	# a plain file that launchctl's boot cleanup removes, to show that it ran
	echo canary > "$tmp/canary"
	chown tester "$tmp/canary"
	if [[ $(stat -c %d "$run/mounted") == "$(stat -c %d "$run")" || $(stat -c %d "$tmp/mounted") == "$(stat -c %d "$tmp")" ]]; then
		none "a mount has the device number of its parent"
	else
		mounted_boot "$2"
	fi
	# a busy mount must not end the script before the report; nothing is deleted below it
	umount "$run/mounted" "$tmp/mounted" || umount -l "$run/mounted" "$tmp/mounted" || :
}

expected() {
	echo "A var-run bug"
	echo "A tmp ok"
	echo "B var-run bug"
	echo "B tmp bug"
	echo "C var-run ok"
	echo "C tmp ok"
}

report() { # <logs>
	[[ -f $1/results.tsv ]] || die "no results"
	{
		echo "### who deletes through a mount, $(uname -m)"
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
	mkdir -p "$2" /work/cwd /work/bins
	chown tester /work/cwd
	logs=$(realpath "$2")
	chmod a+rx /work
	cd /work/cwd
	bins=/work/bins
	cp "$root/bin/darlingserver" "$bins/darlingserver.nightly"
	cp "$libexec/bin/launchctl" "$bins/launchctl.nightly"
	cp "$new/darlingserver" "$bins/darlingserver.new"
	cp "$new/launchctl" "$bins/launchctl.new"
	! cmp -s "$bins/darlingserver.nightly" "$bins/darlingserver.new" || die "the build equals the nightly's darlingserver"
	! cmp -s "$bins/launchctl.nightly" "$bins/launchctl.new" || die "the build equals the nightly's launchctl"

	mount_arm A nightly new
	mount_arm B new nightly
	mount_arm C new new

	report "$logs"
}

case ${1:-} in
ldd) check_ldd "$2" ;;
all) all "$2" "$3" ;;
report) report "$2" ;;
*) die "unknown command: ${1:-}" ;;
esac
