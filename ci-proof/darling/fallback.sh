#!/usr/bin/env bash
# Host tests of darling fix/no-fallback-for-used-prefix.
set -u
S=${OUT:?}
R=${DARLING_FALLBACK:?}
H=$(cd "$(dirname "$0")" && pwd)
SHA=341024c5a95b0a543ba8e854ada446a88d7b95b8
BASE=$SHA~1
fail=0
note() { echo "$*"; case $* in FAIL*) fail=1 ;; esac; }
[ "$(git -C "$R" rev-parse HEAD)" = "$SHA" ] || note "FAIL worktree is not at the tested commit"
[ -z "$(git -C "$R" status --porcelain)" ] || note "FAIL worktree is not clean"
echo "tested $SHA"
mkdir -p "$S/tmp" "$S/out"
export TMPDIR=$S/tmp
run=$(mktemp -d "$S/out/run.XXXXXX")
cc="cc -std=gnu11 -g -O2 -Wall -D_GNU_SOURCE"

bash -n "$R/tests/mldr/run-emu-unit-tests.sh" && sh -n "$R/tests/launcher/extract-fallback.sh" \
	&& note "PASS shell syntax" || note "FAIL shell syntax"

mkdir -p "$run/include"
sed -e 's|\${CMAKE_INSTALL_PREFIX}|/usr|g' -e 's|\${CMAKE_INSTALL_LIBDIR}|lib|g' -e 's|@[A-Z_]*@||g' \
	-e 's|^#cmakedefine \(.*\)|/* #undef \1 */|' "$R/src/include/darling-config.h.in" > "$run/include/darling-config.h"
if $cc -DINSTALL_PREFIX='"/usr"' -fsyntax-only -I"$run/include" -I"$R/src/startup" "$R/src/startup/darling.c" > "$run/syntax.log" 2>&1
then note "PASS syntax darling.c"
else note "FAIL syntax darling.c"; grep -m5 error "$run/syntax.log"
fi

# build_and_run <tree> <name>: the test of the tested commit against the launcher sources of <tree>.
# 90 means it did not build.
build_and_run() {
	local tree=$1 d=$run/$2
	mkdir -p "$d/build"
	sh "$R/tests/launcher/extract-fallback.sh" "$tree/src/startup/darling.c" "$d/build/fallback.inc" || return 90
	$cc -I"$R/src/startup" -I"$d/build" "$R/tests/launcher/fallback.c" "$tree/src/startup/launcher-mode.c" \
		-o "$d/build/t" > "$d/build.log" 2>&1 || { grep -m5 error "$d/build.log"; return 90; }
	"$d/build/t" > "$d/test.log" 2>&1
}
copy_tree() {
	mkdir -p "$1"
	git -C "$R" archive "$SHA" src/startup | tar x -C "$1"
}

echo "== before: darling.c of the base commit"
copy_tree "$run/base-tree"
git -C "$R" show "$BASE:src/startup/darling.c" > "$run/base-tree/src/startup/darling.c"
build_and_run "$run/base-tree" before; rc=$?
cat "$run/before/test.log"
if [ $rc = 1 ] && grep -q '^FAIL used prefix without fuse-overlayfs' "$run/before/test.log" \
	&& grep -q '^FAIL used prefix on which fuse-overlayfs failed' "$run/before/test.log" \
	&& grep -q '^FAIL used prefix, terminal: copy can be chosen' "$run/before/test.log"
then note "PASS the old chooseFsMode() copies into a used prefix without a warning"
else note "FAIL the test does not fail as expected before the fix (rc=$rc)"
fi

echo "== after"
build_and_run "$R" after; rc=$?
cat "$run/after/test.log"
[ $rc = 0 ] && note "PASS launcher_fallback" || note "FAIL launcher_fallback (rc=$rc)"
[ "$(id -u)" != 0 ] || note "FAIL run as root: the unreadable cases were skipped"

for m in no-log log-error no-guard refuse-fuse refuse-new no-warning-stop no-warning-question warning-always; do
	echo "== mutation $m"
	copy_tree "$run/$m-tree"
	python3 -I "$H/fallback-mutate.py" "$run/$m-tree" "$m" || { note "FAIL mutation $m not applied"; continue; }
	build_and_run "$run/$m-tree" "$m"; rc=$?
	grep '^FAIL' "$run/$m/test.log"
	if [ $rc = 1 ] && grep -q '^FAIL ' "$run/$m/test.log"; then note "PASS mutation $m is caught"
	else note "FAIL mutation $m not caught (rc=$rc)"
	fi
done

echo "== neighbouring tests"
src=$R/src/startup
for t in "mode launcher-mode.c launcher-server.c" "status launcher-status.c launcher-mode.c"; do
	set -- $t
	name=$1; shift
	files=()
	for f in "$@"; do files+=("$src/$f"); done
	if $cc -I"$src" "$R/tests/launcher/$name.c" "${files[@]}" -o "$run/$name" > "$run/$name.log" 2>&1 \
		&& "$run/$name" >> "$run/$name.log" 2>&1
	then note "PASS launcher_$name"
	else note "FAIL launcher_$name"; grep -m5 -E 'error|FAIL' "$run/$name.log"
	fi
done

echo "logs: $run"
[ $fail = 0 ] && { echo "VERDICT: PASS"; exit 0; }
echo "VERDICT: FAIL"; exit 1
