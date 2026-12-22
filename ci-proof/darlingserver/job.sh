#!/usr/bin/env bash
# Host tests of darlingserver fix/unusable-overlay-fallback: mounts overlays only in its own user namespace.
set -u
S=${OUT:?}
H=$(cd "$(dirname "$0")" && pwd)
R=${DSERVER:?}
SHA=c51d7691478d527e2091a8d6e8eef8bac88a4f85
C=${GEN:?}
G=${GEN:?}
L=${LIBSIMPLE_INCLUDE:?}
fail=0
note() { echo "$*"; case $* in FAIL*) fail=1 ;; esac; }
[ "$(git -C "$R" rev-parse HEAD)" = "$SHA" ] || note "FAIL worktree is not at the tested commit"
[ -z "$(git -C "$R" status --porcelain)" ] || note "FAIL worktree is not clean"
echo "tested $SHA, kernel $(uname -r)"
mkdir -p "$S/tmp" "$S/out"
export TMPDIR=$S/tmp
rm_run=$(mktemp -d "$S/out/run.XXXXXX")

bash -n "$R/tests/run-host.sh" && note "PASS shell syntax run-host.sh" || note "FAIL shell syntax run-host.sh"
if c++ -std=c++17 -fsyntax-only -D_GNU_SOURCE -DDSERVER_SINGLE_THREADED=1 -DDSERVER_EXTENDED_DEBUG=0 \
	-I"$C/gen/include" -I"$C/gen/internal-include" -I"$G/codesign-include" -I"$C/cfg" -I"$R/internal-include" \
	-I"$R/include" -I"$R/src" -I"$G/include" -I"$G/internal-include" -I"$R/duct-tape/include" -I"$L" \
	"$R/src/darlingserver.cpp" > "$rm_run/syntax.log" 2>&1
then note "PASS syntax darlingserver.cpp"
else note "FAIL syntax darlingserver.cpp"; grep -m5 error "$rm_run/syntax.log"
fi

echo "== after the fix"
if sh "$R/tests/run-host.sh" overlay_usable "$R" > "$rm_run/after.log" 2>&1
then note "PASS overlay_usable"
else note "FAIL overlay_usable"
fi
cat "$rm_run/after.log"
grep -q '^SKIP' "$rm_run/after.log" && note "FAIL the real overlay cases did not run"
# information only: what a lookup gives on this kernel, per real overlay, the good one first
echo "lookups on the real overlays:"
grep -E '^opening proc through the overlay|mounted the overlay read-only' "$rm_run/after.log"

# "no-check" is the behaviour before the fix: whatever was mounted was accepted.
for m in no-check statvfs-error read-only open-error follow-link leak; do
	echo "== mutation $m"
	d=$rm_run/$m
	mkdir "$d"
	git -C "$R" archive "$SHA" src tests internal-include | tar x -C "$d"
	python3 -I "$H/mutate.py" "$d/src/darlingserver.cpp" "$m" || { note "FAIL mutation $m not applied"; continue; }
	sh "$R/tests/run-host.sh" overlay_usable "$d" > "$d.log" 2>&1; rc=$?
	grep -E '^(FAIL|SKIP|opening)' "$d.log"
	# only a failed check counts, never a program that did not build or crashed
	if [ $rc = 1 ] && grep -q '^FAIL ' "$d.log"; then note "PASS mutation $m is caught"
	else note "FAIL mutation $m not caught (rc=$rc)"; tail -5 "$d.log"
	fi
done

echo "== neighbouring tests"
for t in prefix_preinit launchd_handshake prefix_setup; do
	if sh "$R/tests/run-host.sh" "$t" "$R" > "$rm_run/$t.log" 2>&1
	then note "PASS $t"
	else note "FAIL $t"; tail -5 "$rm_run/$t.log"
	fi
done

echo "logs: $rm_run"
[ $fail = 0 ] && { echo "VERDICT: PASS"; exit 0; }
echo "VERDICT: FAIL"; exit 1
