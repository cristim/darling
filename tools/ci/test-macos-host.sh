#!/bin/bash
# Test of macos-host.sh, on a small tree of stand-in suites: the exit status, the states, and that everything that did not run
# is named in the job summary. Then planted defects in a copy of the script; each must turn the test red. Needs a Mac.
# usage: test-macos-host.sh
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/test-macos-host.XXXXXX"); trap 'rm -rf -- "$work"' EXIT
tree=$work/tree t=$work/tree/tests/mldr/macos p=../../../src/startup/mldr/macos
mkdir -p "$tree/tools/ci" "$t/dmac" "$tree/src/startup/mldr/macos/dyld-port" "$tree/src/startup/mldr/macos/libsystem/libc"
mkdir -p "$work/bin"; printf '#!/bin/sh\necho "$VM"\n' > "$work/bin/sysctl"; chmod +x "$work/bin/sysctl" # for kern.hv_vmm_present
export PATH=$work/bin:$PATH VM=0
host() { GITHUB_STEP_SUMMARY=$s bash "$tree/tools/ci/macos-host.sh" "$1" "$work/out" > "$work/log" 2>&1 || rc=$?; } # GROUP
stand_in() { printf '#!/bin/bash\n%s\n' "$2" > "$t/$1.sh"; } # NAME BODY

check() { # SCRIPT: 0 when it behaves; prints the first difference
	local rc=0 s=$work/summary want
	rm -rf "$tree/build-macos" "$t"/*.sh "$t/dmac"/*.sh "$t/$p/dyld-port"/*.sh "$t/$p/libsystem/libc"/*.sh
	cp "$1" "$tree/tools/ci/macos-host.sh"; : > "$s"
	stand_in arch_lint 'echo "ok: one"; echo "  SKIP: row-in-ok needs an engine"'
	stand_in gmem_run 'echo "ok: one"; echo "SKIP row-in-fail: no engine"; echo "FAIL: planted"; exit 1'
	stand_in binder_run 'echo nothing'                  # ends with 0, but shows no row
	stand_in map32_run 'echo "ok: one"; echo "FAIL: x"' # ends with 0, but shows a FAIL
	stand_in run 'echo "ok: one"; lldb || echo "FAIL: no region listing (lldb attach failed?)"; exit 2'
	stand_in dmac/ci 'echo "ok: must not run"'
	host quick
	[ "$rc" = 1 ] || { echo "status $rc with failing suites"; return 1; }
	for want in '### quick: 2 ok, 1 in part, 0 differ here, 3 FAIL; 1 not run, ' '| ok | arch_lint | 1 |' '| FAIL | gmem_run | 1 |' \
		'| FAIL | binder_run | 0 |' '| FAIL | map32_run | 1 |' '| part | mapper | 1 |' \
		'| arch_lint | SKIP: row-in-ok needs an engine |' '| gmem_run | SKIP row-in-fail: no engine |' \
		'| mapper | stopped at its lldb step' '| dmac/ci | probes for Rosetta' '| machsrv_unit | not in this tree |'; do
		grep -qF -- "$want" "$s" || { echo "the summary lacks: $want"; return 1; }
	done
	stand_in gmem_run 'echo "ok: one"'; cp "$t/gmem_run.sh" "$t/binder_run.sh"; cp "$t/gmem_run.sh" "$t/map32_run.sh"; rc=0
	host quick
	[ "$rc" = 0 ] || { echo "status $rc without a failing suite"; return 1; }
	# a row about macOS itself that does not hold: a fact about a virtual machine, a failure on a Mac; never passed
	stand_in run 'echo "ok: one"; echo "quirk_exec_mmap: DOES NOT HOLD"; exit 1'; rc=0; : > "$s"; VM=1 host quick
	[ "$rc" = 0 ] && grep -qF '### quick: 5 ok, 0 in part, 1 differ here, 0 FAIL' "$s" &&
		grep -qE '^\| mapper \| quirk_exec_mmap does not hold here: macOS [0-9.]+ \(.*\) on a virtual machine' "$s" || { echo "quirk, virtual: status $rc"; return 1; }
	rc=0; VM=0 host quick; [ "$rc" = 1 ] || { echo "quirk, real hardware: status $rc"; return 1; }
	rc=0; rm -f "$t"/*.sh "$t/dmac"/*.sh
	host quick
	[ "$rc" = 1 ] || { echo "status $rc when no suite ran"; return 1; }
	rc=0; : > "$s"; host lookups
	[ "$rc" = 0 ] && grep -qF '| libsystem_bootstrap | not in this tree |' "$s" || { echo "lookups with no suites in tree: status $rc"; return 1; }
	stand_in libsystem_bootstrap 'echo "ok: one"'; rc=0; : > "$s"; host lookups
	[ "$rc" = 1 ] && grep -qF '| libsystem_bootstrap | the guest dyld and launcher were not built |' "$s" || { echo "lookups with suite but no dyld: status $rc"; return 1; }
	rm "$t/libsystem_bootstrap.sh"
	stand_in $p/libsystem/libc/fetch 'echo broken; exit 3'; stand_in $p/dyld-port/run 'echo "ok: one"'; rc=0; : > "$s"; host lookups
	[ "$rc" = 1 ] && grep -qF '| FAIL | musl |' "$s" || { echo "lookups with failing musl and no lookup suites: status $rc"; return 1; }
	rm "$t/$p/libsystem/libc/fetch.sh" "$t/$p/dyld-port/run.sh"
	# 0 checks passed must not count as a row
	stand_in arch_lint 'echo "0 checks passed"'; rc=0; : > "$s"; host quick
	[ "$rc" = 1 ] && grep -qF '| FAIL | arch_lint | 0 |' "$s" || { echo "0 checks passed: status $rc"; return 1; }
	# part and differs must not mask a timeout (142) or signal crash (139)
	stand_in run 'echo "ok: one"; lldb || echo "FAIL: no region listing (lldb attach failed?)"; exit 142'; rc=0; : > "$s"; host quick
	[ "$rc" = 1 ] && grep -qF '| FAIL | mapper |' "$s" || { echo "mapper timeout masked as part: status $rc"; return 1; }
	stand_in run 'echo "ok: one"; echo "quirk_exec_mmap: DOES NOT HOLD"; exit 139'; rc=0; : > "$s"; VM=1 host quick
	[ "$rc" = 1 ] && grep -qF '| FAIL | mapper |' "$s" || { echo "mapper crash masked as differs: status $rc"; return 1; }
	rm "$t"/*.sh
	# builds print no rows; without one of them its guests do not run
	rm -rf "$tree/build-macos"; rc=0; : > "$s"
	stand_in $p/libsystem/libc/fetch 'mkdir -p "$1/src/string"; echo x > "$1/src/string/memcpy.c"; echo fetched'
	stand_in $p/dyld-port/build 'echo linked'
	stand_in $p/dyld-port/run 'echo "ok: one"'; stand_in $p/dyld-port/lazy 'echo "ok: one"'; host guests
	[ "$rc" = 1 ] && grep -qF 'left no dyld' "$s" || { echo "a build without its product: status $rc"; return 1; }
	stand_in $p/dyld-port/build 'mkdir -p build-macos/dyld/out; echo x > build-macos/dyld/out/dyld; echo linked'; rc=0; host guests
	[ "$rc" = 0 ] && grep -qF '| ok | dyld-port/lazy | 1 |' "$s" || { echo "guests: status $rc, or no lazy"; return 1; }
	stand_in $p/dyld-port/build 'echo broken; exit 3'; rc=0
	host guests
	[ "$rc" = 1 ] && grep -qF '| dyld-port/lazy | the guest dyld and launcher were not built |' "$s" || { echo "guests without dyld: status $rc"; return 1; }
}
bad=0
if why=$(check "$here/macos-host.sh"); then echo "ok: states, status and summary"; else echo "FAIL: $why"; exit 1; fi # a planted defect proves nothing then
plant() { # NAME SED-EXPRESSION
	sed -e "$2" "$here/macos-host.sh" > "$work/planted"
	if cmp -s "$here/macos-host.sh" "$work/planted"; then echo "FAIL: $1 changed nothing"; bad=1
	elif why=$(check "$work/planted"); then echo "FAIL: not caught: $1"; bad=1
	else echo "ok: caught: $1 ($why)"; fi
}
plant "rows that a suite skips are dropped" '/"\$SKIPPED" "\$log"/d'
plant "suites that do not run are dropped" '/case \$1 in part/d'
plant "the summary has no list of what did not run" '/"\$out\/off"$/{/GITHUB/!s/^			sed.*$/:/;}'
plant "a suite without a row passes" 's/ && \[ "\$rows" -gt 0 \] && \[ "\$fails" = 0 \]/ \&\& [ "$fails" = 0 ]/'
plant "a FAIL line with status 0 passes" 's/ && \[ "\$fails" = 0 \]; then/; then/'
plant "a failed suite does not count" 's/failed=\$((failed + 1))/:/'
plant "a build is judged by its rows" 's/^	build musl /	suite musl /; s/^	suite musl 300 "[^"]*"/	suite musl 300/'
plant "a build without its product passes" '/left no /d'
plant "the quirk counts as passed" 's/differ=\$((differ + 1))/passed=$((passed + 1))/'
plant "the quirk may fail on real hardware" 's/ && \[ "\$vm" = "a virtual machine" \]//'
plant "a failed build passes" 's/^	\[ "\$rc" = 0 \] || { failure .*/	true/'
plant "a group without a suite passes" '/no suite of this group ran/d'
plant "lookups bypass ignores failed builds" 's/ && \[ "\$failed" = 0 \]//'
plant "lookups bypass ignores not-run suites" 's/\[ "\$(grep -c .\^not run. "\$out\/table")" = 0 \]/true/'
plant "quick shares lookups all-absent bypass" 's/\[ "\$group" = lookups \] && //'
plant "zero checks passed counts as a row" 's/\[1-9\]\[0-9\]\* (rows|checks) passed/[0-9]+ (rows|checks) passed/'
plant "part masks a timeout" 's/ && \[ "\$rc" -gt 0 \] && \[ "\$rc" -lt 128 \]//'
plant "differs masks a crash" 's/\[ "\$rc" = 1 \] && /[ "$rc" != 0 ] \&\& /'
[ $bad = 0 ] && echo "test-macos-host: all as expected"
exit $bad
