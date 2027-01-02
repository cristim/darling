#!/bin/bash
# Runs the test suites of Darling's macOS host port on an arm64 Mac, one group per call.
# usage: macos-host.sh quick|guests|lookups <output directory>
#   quick    host tools and unit tests: clang only, nothing is fetched, no guest starts
#   guests   builds the guest dyld and the private libSystem from pinned sources and runs arm64 guests
#   lookups  arm64 guests that look names up in the launchd of this Mac (they register nothing)
# A suite is switched on by its file, so the same script serves a tree that has only some of them. Each suite ends up in
# one of these states, and only the first counts as passed:
#   ok       ended with 0, printed at least one passed row and no FAIL line
#   part     every row before its lldb step passed; that step and what follows it did not run
#   FAIL     anything else, a suite without a single row included
#   not run  it is in the tree, but cannot run here; the reason is printed
#   absent   it is not in this tree
#   differs  every row before it passed, then a row about macOS itself did not hold on this machine; the machine is named. It is
#            not passed, and what follows that row did not run
# A build or fetch that suites need is no suite: it is "built" when it ended with 0 and left its product, which counts as
# nothing, or FAIL.
# What did not run is listed by name and reason at the end of the output and in the summary of the job, whatever else happens:
# suites of the last three states, and the rows that a suite itself reports as skipped, also when that suite fails.
# Ends with 1 if a suite failed or if none ran. Needs no screen, no Rosetta, no lldb and no rights beyond the user's own.
set -uo pipefail
case $#:${1:-} in 2:quick | 2:guests | 2:lookups) ;; *) sed -n '3s/^# //p' "$0" >&2; exit 64 ;; esac
group=$1
src=$(cd "$(dirname "$0")/../.." && pwd -P); mkdir -p "$2"; out=$(cd "$2" && pwd -P); logs=$out/logs
mkdir -p "$logs" "$out/bin"; : > "$out/table"; : > "$out/off"
# the macOS port has moved once; both places are known
t=tests/mldr/macos p=src/startup/mldr/macos emu=src/startup/mldr/emu engine=/macos
[ -d "$src/$t" ] || { t=tests/mldr-macos p=src/startup/mldr-macos emu=src/startup/mldr-macos/emu engine=; }
dh=src/desktop-integration/darlinghost bridge=src/desktop-integration/macos-bridge
b=$src/build-macos # where the suites leave their output and look for the output of others
passed=0 partly=0 failed=0 differ=0
vm=$(sysctl -n kern.hv_vmm_present 2> /dev/null); case $vm in 1) vm="a virtual machine" ;; 0) vm="real hardware" ;; *) vm="unknown hardware" ;; esac
sip=$(csrutil status 2> /dev/null | sed 's/^System Integrity Protection status/SIP/; s/\.$//')
machine="macOS $(sw_vers -productVersion) ($(sw_vers -buildVersion)) on $vm${sip:+, $sip}"
export JOBS="${JOBS:-3}"

# attaching a debugger needs a right that a runner should not need: a suite that tries gets this, and it leaves a mark
printf '#!/bin/sh\n: > "%s/lldb-called"\necho "lldb is switched off in tools/ci/macos-host.sh" >&2\nexit 1\n' "$out/bin" > "$out/bin/lldb"
chmod +x "$out/bin/lldb"; PATH=$out/bin:$PATH

note() { # STATE NAME ROWS SECONDS TEXT
	printf '%s\t%s\t%s\t%s\t%s\n' "$@" >> "$out/table"
	printf '%-8s %-34s %5s rows %5s s  %s\n' "$@"
	case $1 in part | differs | "not run" | absent) printf '%s\t%s\n' "$2" "$5" >> "$out/off" ;; esac
}
in_tree() { # NAME FILE
	[ -e "$src/$2" ] || { note absent "$1" - - "not in this tree"; return 1; }
}
not_run() { in_tree "$1" "$2" && note "not run" "$1" - - "$3"; } # NAME FILE REASON

# bounded SECONDS COMMAND...: in a process group of its own, which is ended with the command
bounded() {
	perl -e '
		my $s = shift; my $p = fork; die "fork: $!" unless defined $p;
		if (!$p) { setpgrp(0, 0); exec @ARGV; exit 127 }
		my $stop = sub { my $sig = shift; kill "TERM", -$p; sleep 2; kill "KILL", -$p; waitpid($p, 0); exit($sig eq "ALRM" ? 142 : $sig eq "INT" ? 130 : 143) };
		$SIG{ALRM} = $stop; $SIG{INT} = $stop; $SIG{TERM} = $stop;
		alarm $s; waitpid($p, 0); my $r = $?; alarm 0; kill "KILL", -$p;
		exit($r & 127 ? 128 + ($r & 127) : $r >> 8)' "$@"
}
FAILED='^[[:space:]]*FAIL'
failure() { # NAME SECONDS STATUS ROWS T0 LOG
	local text
	text="status $3, $(grep -cE "$FAILED" "$6") FAIL lines: $(grep -m1 -E "$FAILED" "$6" || tail -1 "$6")"
	[ "$3" != 142 ] || text="over $2 s"
	echo "----- $1, the end of its log"; tail -60 "$6"; echo "-----"
	failed=$((failed + 1)); note FAIL "$1" "$4" $((SECONDS - $5)) "$(printf '%s\n' "$text" | tr '\t' ' ' | cut -c1-400)"
}
# build NAME SECONDS PRODUCT FILE [ARGUMENT...]: a step without rows that others need
build() {
	local name=$1 secs=$2 product=$3 file=$4 log=$logs/${1//\//-}.log rc=0 t0=$SECONDS; shift 4
	in_tree "$name" "$file" || return 1
	(cd "$src" && bounded "$secs" /bin/bash "$file" "$@") > "$log" 2>&1 < /dev/null || rc=$?
	[ "$rc" != 0 ] || [ -s "$product" ] || { rc=1; echo "FAIL: it ended with 0, but left no ${product##*/}" >> "$log"; }
	[ "$rc" = 0 ] || { failure "$name" "$secs" "$rc" - "$t0" "$log"; return 1; }
	note built "$name" - $((SECONDS - t0)) "$(tail -1 "$log")"
}
# suite NAME SECONDS FILE [ARGUMENT...]: runs FILE with the shell or python. LLDB=1: it ends in an lldb step, see "part"
suite() {
	local name=$1 secs=$2 file=$3 log=$logs/${1//\//-}.log rc=0 rows fails t0=$SECONDS state text run=(/bin/bash); shift 3
	in_tree "$name" "$file" || return 0
	case $file in *.py) run=(python3 -I) ;; esac
	rm -f "$out/bin/lldb-called"
	(cd "$src" && bounded "$secs" "${run[@]}" "$file" "$@") > "$log" 2>&1 < /dev/null || rc=$?
	rows=$(LC_ALL=C grep -acE "$ROW" "$log"); fails=$(LC_ALL=C grep -acE "$FAILED" "$log")
	if [ "$rc" = 0 ] && [ "$rows" -gt 0 ] && [ "$fails" = 0 ]; then
		state=ok text=$(tail -1 "$log"); passed=$((passed + 1))
	elif [ "${LLDB:-0}" = 1 ] && [ "$rc" -gt 0 ] && [ "$rc" -lt 128 ] && [ "$rows" -gt 0 ] && [ "$fails" = 1 ] && [ -e "$out/bin/lldb-called" ] &&
		grep -q '^FAIL: no region listing (lldb attach failed?)$' "$log"; then
		state=part text="stopped at its lldb step, which is not run here"; partly=$((partly + 1))
	elif [ "$rc" = 1 ] && [ "$rows" -gt 0 ] && [ "$fails" = 0 ] && [ "$vm" = "a virtual machine" ] &&
		[ "$(tail -1 "$log")" = "quirk_exec_mmap: DOES NOT HOLD" ]; then
		# The guests of the rows before it ran, so mapping without PROT_EXEC and adding it later, as the mapper does, works here.
		state=differs text="quirk_exec_mmap does not hold here: $machine"; differ=$((differ + 1))
	else
		state=FAIL
	fi
	LC_ALL=C grep -aiE "$SKIPPED" "$log" | LC_ALL=C grep -avixE '[[:space:]]*SKIPPED: none[[:space:]]*' | tr '\t' ' ' | sed "s|^[[:space:]]*|$name	|" >> "$out/off"
	[ $state != FAIL ] || { failure "$name" "$secs" "$rc" "$rows" "$t0" "$log"; return 1; }
	note "$state" "$name" "$rows" $((SECONDS - t0)) "$(printf '%s\n' "$text" | tr '\t' ' ' | cut -c1-400)"
}
ROW='^[[:space:]]*(ok|caught|red)([[:space:]:]|$)|(^|[[:space:]])(OK|PASS)([[:space:]:(]|$)|[1-9][0-9]* (rows|checks) passed'
SKIPPED='^[[:space:]]*(skip(ped)?|not run)([[:space:]:]|$)|[^a-z]skipped([^a-z]|$)'

# the guest dyld, the launcher and the private libSystem; run.sh runs the suites of its folder after deps.sh, which needs lldb,
# so they are called one by one here
build_guests() {
	in_tree dyld "$p/dyld-port/run.sh" || return 1
	build musl 300 "$b/musl/src/string/memcpy.c" "$p/libsystem/libc/fetch.sh" "$b/musl" || return 1
	build dyld 1200 "$b/dyld/out/dyld" "$p/dyld-port/build.sh" || return 1
	SKIP_BUILD=1 LLDB=1 suite dyld-port/run 900 "$p/dyld-port/run.sh"
}

quick() {
	local n
	suite arch_lint 120 "$t/arch_lint.sh"
	suite arch_lint-self-test 300 "$t/arch_lint.sh" --self-test
	for n in launcher_imports launchd_env_unit prefix_account_unit gmem_run binder_run map32_run machsrv_unit machsrv_dict_unit \
		machsrv_table_unit machsrv_symgate shared_cache guest_sys_run guest_sys_fd guest_sys_mt guest_stop_run guest_thr_run \
		guest_mach_unit guest_mach_calls_unit region_check_test; do
		suite "$n" 600 "$t/$n.sh"
	done
	suite libsystem_strip_test 60 "$t/libsystem_strip_test.py" "$src/$p/libsystem/strip_dep.py"
	not_run fetch_sparse "$t/fetch_sparse.sh" "needs a full, non-sparse darling-libdispatch checkout"
	LLDB=1 suite mapper 300 "$t/run.sh"
	export OUT="$out/dmac"
	build dmac/build 120 "$out/dmac/dmac" "$p/dmac/build.sh" && export DMAC="$OUT/dmac"
	suite dmac/docs 60 "$t/dmac/docs_check.sh"
	suite dmac/pick 120 "$t/dmac/pick.sh"
	suite dmac/argv 300 "$t/dmac/argv_test.sh"
	suite dmac/bplist 300 "$t/dmac/bplist_unit.sh"
	PART=plist suite dmac/bundle-plist 300 "$t/dmac/bundle.sh"
	suite dmac/prefix_start 600 "$t/dmac/prefix_start.sh"
	unset OUT DMAC
	suite bridge 600 "$bridge/run.sh"
	suite darlinghost/channel 900 "$dh/tests/channel.sh" --host arm64 --quick
	suite darlinghost/region 600 "$dh/tests/region.sh" --host arm64
	suite darlinghost/log 300 "$dh/tests/log.sh"
	suite darlinghost/shared 300 "$dh/tests/shared.sh" --host arm64
	not_run darlinghost/window "$dh/tests/window/window.sh" "its planted defects take too long for every pull request"
	not_run dmac/diff_test "$t/dmac/diff_test.sh" "up to two hours"
	not_run dmac/probes "$t/dmac/probes.py" "its planted defects take too long for every pull request"
	not_run dmac/ci "$t/dmac/ci.sh" "probes for Rosetta; its steps are called one by one"
}

guests() {
	local n ready=0
	LLDB=1 suite libsystem_run 600 "$t/libsystem_run.sh"
	build_guests && ready=1
	for n in lazy libc dl tlv threads lock pthread libc_threads mach_thread_np rwlock unwind_sections cxx libcxx libcxx_sys; do
		guest_suite "dyld-port/$n" 2400 "$p/dyld-port/$n.sh"
	done
	for n in mach_m3 mach_m6 libsystem_mach libsystem_machmsg libsystem_dispatch_syms libsystem_dispatch_syms2 \
		libsystem_dispatch_syms3 libsystem_helpers libsystem_zone libsystem_qos libdispatch_run \
		libsystem_oslock libsystem_objcsup libsystem_dyld_objc libsystem_libm libsystem_libcfn cxa_demangle libobjc_run; do
		guest_suite "$n" 1200 "$t/$n.sh"
	done
	with_dmac
	not_run vchroot_escape "$t/vchroot_escape/run.py" "needs a portable temp dir and syscalls.master"
	not_run guest_commpage "$t/guest_commpage.sh" "needs the FEX engine"
	not_run ppc_time "$t/ppc_time.sh" "needs the Dolphin engine"
	not_run ppc_libc "$t/ppc_libc.sh" "needs the Dolphin engine"
	not_run sandbox_test "$t/first_window/sandbox_test.py" "needs dh-run and dh-provider, for its two memory rows"
	not_run first_window "$t/first_window/first_window.sh" "needs a screen"
	not_run x86guest "$t/x86guest/run.sh" "needs the FEX engine and lldb"
	not_run i386guest "$t/i386guest/run.sh" "needs the FEX engine, a PowerPC and i386 linker and lldb"
	not_run ppcguest "$t/ppcguest/run.sh" "needs the Dolphin engine, a PowerPC toolchain and lldb"
	for n in fex m68k ppc; do not_run "engine $n" "$emu/$n$engine/run.sh" "fetches and builds an engine"; done
}
guest_suite() { # NAME SECONDS FILE [ARGUMENT...], for a suite that needs build_guests
	in_tree "$1" "$3" || return 0
	if [ "$ready" = 1 ]; then suite "$@"; else note "not run" "$1" - - "the guest dyld and launcher were not built"; fi
}
with_dmac() { # needs the engines folder that the suites above have filled
	local lib=$b/dyld/out/libc/root/usr/lib/libSystem.B.dylib
	[ "$ready" = 1 ] || return 0
	in_tree "dmac with guests" "$p/dmac/build.sh" || return 0
	OUT="$out/dmac" build dmac/build 120 "$out/dmac/dmac" "$p/dmac/build.sh" || return 0
	export DMAC="$out/dmac/dmac"
	OUT="$out/dmac" REQUIRE=arm64 guest_suite dmac/run 300 "$t/dmac/run.sh"
	OUT="$out/dmac" REQUIRE=arm64 guest_suite dmac/libsys 600 "$t/dmac/libsys.sh"
	OUT="$out/dmac" REQUIRE=arm64 PART=run guest_suite dmac/bundle-run 300 "$t/dmac/bundle.sh"
	OUT="$out/dmac" REQUIRE=arm64 guest_suite dmac/prefix_start 600 "$t/dmac/prefix_start.sh"
	guest_suite mach_mode 300 "$t/mach_mode/run.sh" "$DMAC" "$b" "$lib" "$out/mach_mode"
	guest_suite own_process 600 "$t/own_process/run.sh" "$DMAC" "$b" "$lib" "$out/own_process"
	unset DMAC
}

lookups() {
	local n ready=0
	build_guests && ready=1
	for n in libsystem_bootstrap libsystem_bsd libsystem_m2 libsystem_mach_ext libsystem_machbs libsystem_thr_mach mach_m4 \
		machlaunch_run machsrv_run machsrv_m1_run; do
		guest_suite "$n" 600 "$t/$n.sh"
	done
}

finish() { # also when the script is stopped half way
	local rc=$? sum
	trap - EXIT
	sum="$group: $passed ok, $partly in part, $differ differ here, $failed FAIL; $(grep -c '^not run' "$out/table") not run, $(grep -c '^absent' "$out/table") not in this tree"
	[ $complete = 1 ] || { sum+="; STOPPED EARLY"; printf '%s\t%s\n' "the rest of the group" "stopped after $(tail -1 "$out/table" | cut -f2)" >> "$out/off"; }
	echo; echo "macos-host: not run:"; sed 's/	/: /; s/^/  /' "$out/off"; echo "macos-host: $sum"
	if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
		{
			echo "### $sum"; echo; echo "$machine"; echo; echo '| state | suite | passed rows | seconds | |'; echo '|---|---|---|---|---|'
			grep -E '^(ok|part|differs|FAIL|built)' "$out/table" | sed 's/|/\\|/g; s/	/ | /g; s/^/| /; s/$/ |/'
			echo; echo '#### Not run'; echo; echo '| suite | what and why |'; echo '|---|---|'
			sed 's/|/\\|/g; s/	/ | /g; s/^/| /; s/$/ |/' "$out/off"
		} >> "$GITHUB_STEP_SUMMARY"
	fi
	exit $rc
}
complete=0
trap finish EXIT; trap 'exit 130' INT; trap 'exit 143' TERM
echo "macos-host: $group, $(uname -m), $machine, $(clang --version | head -1)"
"$group"
complete=1
if [ $((passed + partly + differ)) = 0 ]; then
	if [ "$group" = lookups ] && [ "$failed" = 0 ] && [ "$(grep -c '^absent' "$out/table")" -gt 0 ] &&
		[ "$(grep -c '^not run' "$out/table")" = 0 ]; then
		exit 0
	fi
	echo "macos-host: FAIL: no suite of this group ran"; exit 1
fi
[ "$failed" = 0 ]
