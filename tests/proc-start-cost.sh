#!/bin/sh
# Process start cost in a Darling guest, with and without the environment knobs of a heavy launch (a bench
# script for Xcode sets 3 DYLD_LIBRARY_PATH and 9 DYLD_FRAMEWORK_PATH directories and inserts 7 dylibs).
# Times N runs (default 20) of /usr/bin/true, of xcode-select -p when it is installed, and of a tiny C program
# (proc-start-bench --noop), and prints the median wall time and the median child CPU time (user + system)
# per run in milliseconds. Prints "RESULT <env arm> <program> <median wall> <min wall> <median cpu> <min cpu>".
# It measures and never compares: it fails only when a program cannot be started.
#
# tests.txt (the C program must come first: the guest sees it as /Volumes/SystemRoot/work/t/<cpu>/01):
#   60 tests/proc-start-bench.c
#   1800 tests/proc-start-cost.sh [N]
ulimit -c 0
N=${1:-20}
case $(uname -m) in
	arm64 | aarch64) cpu=arm64 ;;
	*) cpu=$(uname -m) ;;
esac
BENCH=/Volumes/SystemRoot/work/t/$cpu/01
if [ ! -x "$BENCH" ]; then
	echo "FAIL: $BENCH is missing: proc-start-bench.c must be the first line of tests.txt"
	exit 1
fi

work=$(mktemp -d /tmp/proc-start.XXXXXX) || exit 1
trap 'rm -rf "$work"' EXIT

# 3 library and 9 framework directories that exist and hold nothing: every dependent image is looked for in
# all of them first, as in the bench environment where most dependencies are in none of them
lib_dirs= fw_dirs=
for i in 1 2 3; do mkdir "$work/lib$i"; lib_dirs=${lib_dirs:+$lib_dirs:}$work/lib$i; done
for i in 1 2 3 4 5 6 7 8 9; do mkdir "$work/fw$i"; fw_dirs=${fw_dirs:+$fw_dirs:}$work/fw$i; done

# up to 7 dylibs of the guest to insert (any that exist; the bench inserts 7 of its own shims)
inserts= count=0
for lib in libz.1.dylib libiconv.2.dylib libxml2.2.dylib libbz2.1.0.dylib libresolv.9.dylib libexpat.1.dylib libedit.3.dylib libcurses.dylib libsqlite3.dylib libcharset.1.dylib libncurses.5.4.dylib; do
	[ $count -lt 7 ] || break
	[ -f /usr/lib/$lib ] || continue
	inserts=${inserts:+$inserts:}/usr/lib/$lib
	count=$((count + 1))
done
echo "guest $(uname -sm), N=$N, $count dylibs to insert"

diag="DARLING_DISABLE_PTRAUTH=1 DARLING_OSLOG_STDERR=1 DARLING_CRASH_REPORT=1 DARLING_CRASH_FPWALK=1"
status=0

# bench <env arm> <program> [argument...]
bench() {
	arm=$1
	shift
	case $arm in
		plain) out=$("$BENCH" -a "$N" "$@" 2>&1) ;;
		paths) out=$(env DYLD_LIBRARY_PATH="$lib_dirs" DYLD_FRAMEWORK_PATH="$fw_dirs" "$BENCH" -a "$N" "$@" 2>&1) ;;
		insert) out=$(env DYLD_INSERT_LIBRARIES="$inserts" "$BENCH" -a "$N" "$@" 2>&1) ;;
		diag) out=$(env $diag "$BENCH" -a "$N" "$@" 2>&1) ;;
		all) out=$(env $diag DYLD_LIBRARY_PATH="$lib_dirs" DYLD_FRAMEWORK_PATH="$fw_dirs" DYLD_INSERT_LIBRARIES="$inserts" "$BENCH" -a "$N" "$@" 2>&1) ;;
	esac
	rc=$?
	if [ $rc -ne 0 ]; then
		echo "FAIL: $arm $*: $out"
		status=1
		return
	fi
	echo "RESULT $arm $1 $out"
}

programs="/usr/bin/true"
[ -x /usr/bin/xcode-select ] && programs="$programs /usr/bin/xcode-select"
[ -z "$inserts" ] && skip_insert=1

for arm in plain paths insert diag all; do
	case $arm in
		insert | all) [ -z "$skip_insert" ] || continue ;;
	esac
	for prog in $programs; do
		case $prog in
			*xcode-select) bench $arm $prog -p ;;
			*) bench $arm $prog ;;
		esac
	done
	bench $arm "$BENCH" --noop
done

[ $status -eq 0 ] && echo "PASS: process start measured"
exit $status
