#!/usr/bin/env bash
# Verdict: the old transform.c fails, the committed one passes, every mutant fails.
set -u
S=${OUT:?}
H=$(cd "$(dirname "$0")" && pwd)
W=${LIBDISPATCH:?}
export TMPDIR=$S
ulimit -c 0
bad=0
fail() { echo "FAIL: $*"; bad=1; }
echo "tested: $(git -C $W rev-parse HEAD)"
[ -z "$(git -C $W status --porcelain)" ] || fail "worktree has uncommitted changes"
git -C $W show 94f524d:src/transform.c > $S/before.c || fail "cannot read the old transform.c"

one() { # label source wanted-exit
	local d=$S/v-$1 rc
	mkdir -p "$d"
	rm -f "$d/t" "$d/cut.inc" "$d/repotest.inc"
	python3 -I $H/cut.py "$2" "$d/cut.inc" $W/tests/dispatch_transform.c "$d/repotest.inc" || { fail "$1: cut"; return; }
	clang -O2 -g -fblocks -Wall -Wno-unused-function -fsanitize=address,undefined -fno-sanitize-recover=all \
		-ffile-prefix-map=$S=. -I "$d" -I $H $H/harness.c -o "$d/t" || { fail "$1: did not compile"; return; }
	timeout 900 "$d/t" > "$S/$1.log" 2>&1
	rc=$?
	echo "$1: exit $rc ($(grep -E 'failures:|ERROR: |runtime error' "$S/$1.log" | tr '\n' ';'))"
	[ $rc -eq "$3" ] || { fail "$1: exit $rc, wanted $3"; return; }
	case $1 in
	before|after) grep -q '^TOTAL failures:' "$S/$1.log" || fail "$1: did not finish" ;;
	*) grep -qE '^TOTAL failures: [1-9]|ERROR: AddressSanitizer' "$S/$1.log" || fail "$1: exit 1 for another reason" ;;
	esac
}

one before $S/before.c 1
one after $W/src/transform.c 0
for m in b64-noreset b64-noclamp b64-clamp2 b64-notrim b32-noreset b32-case1 b32-case3 b32-case4 b32-case6 b32hex-size; do
	rm -f $S/mut-$m.c
	if python3 -I $H/mutate.py $W/src/transform.c $S/mut-$m.c $m; then
		one $m $S/mut-$m.c 1
	else
		fail "$m: mutation did not apply"
	fi
done
[ $bad -eq 0 ] && echo "VERDICT: PASS" || echo "VERDICT: FAIL"
exit $bad
