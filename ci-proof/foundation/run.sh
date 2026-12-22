#!/usr/bin/env bash
# before / after / mutation runs of the two host tests
set -euo pipefail
S=${OUT:?}
W=${FOUNDATION:?}
P=${OBJC2:?}
BASE=5b1e9c8c8aadd88e9634a1ece37fb43c6f95eb2b
export OBJC_RUNTIME=gnustep-1.8 OBJC_LIBS="-lobjc -lpthread -ldl -lstdc++ -lm" TMPDIR=$S/tmp
ulimit -c 0
[ -z "$(git -C "$W" status --porcelain)" ] || { echo "worktree not clean"; exit 1; }
[ "$(git -C "$W" rev-parse HEAD)" = ee78105b68c9b21db5bc8f08643e7c2e8553c762 ] || { echo "not the pinned commit"; exit 1; }
echo "tested ee78105b68c9b21db5bc8f08643e7c2e8553c762"
mkdir -p "$TMPDIR" "$S/before"
KVC=$W/tests/kvc-struct-value-size-host.sh
NSV=$W/tests/nsvalue-struct-getters-host.sh
for f in NSKeyValueAccessor.m NSValue.m NSDataCompletions.m; do git -C "$W" show $BASE:src/$f >"$S/before/$f"; done

fail() { echo "$1"; exit 1; }

# run NAME SCRIPT CASES SRC_DIR WANTED_STATUS
run() {
    local rc=0
    echo "== $1"
    SRC_DIR=$4 timeout 600 bash "$2" "$P" >"$S/$1.log" 2>&1 || rc=$?
    grep -E '^FAIL|cases,|SUMMARY:|error:' "$S/$1.log" || true
    echo "exit $rc"
    grep -q "^$3 cases, " "$S/$1.log" || fail "$1: test never ran"
    [ "$rc" = "$5" ] || fail "$1: wanted exit $5"
    sed -n 's/^FAILED CASE //p' "$S/$1.log" >"$S/$1.failed"
}

# only NAME ALLOWED_REGEX CASE...: each CASE failed, and nothing outside the regex did
only() {
    local name=$1 allowed=$2 c
    shift 2
    for c in "$@"; do grep -qxF "$c" "$S/$name.failed" || fail "$name: did not fail: $c"; done
    if grep -vE "^($allowed)\$" "$S/$name.failed"; then fail "$name: failed other cases"; fi
}

# asan NAME CASE...: an AddressSanitizer report came with each CASE
asan() {
    local name=$1 c
    shift
    for c in "$@"; do
        awk -v want="FAILED CASE $c" '/ERROR: AddressSanitizer/ {seen = 1}
            /^FAILED CASE / {if ($0 == want && seen) found = 1; seen = 0}
            END {exit !found}' "$S/$name.log" || fail "$name: no AddressSanitizer report for $c"
    done
}

# variant NAME FILE SED_SCRIPT: a copy of the fixed source with one change
variant() {
    mkdir -p "$S/$1"
    sed "$3" "$W/src/$2" >"$S/$1/$2"
    if cmp -s "$W/src/$2" "$S/$1/$2"; then fail "$1: mutation did not apply"; fi
}

# the Nth line matching RE is deleted
nth() { echo "/$1/{x;s/^/x/;/^x\\{$2\\}\$/{x;d};x}"; }

kinds="Range Point Size Rect"
all="Triple $kinds"
cases() { local path=$1 value=$2 k; shift 2; for k in "$@"; do echo "$k, $path, $value"; done; }

run before "$KVC" 75 "$S/before" 1
for p in method ivar; do
    mapfile -t list < <(cases $p longer $all)
    for c in "${list[@]}"; do grep -qxF "$c" "$S/before.failed" || fail "before: did not fail: $c"; done
    mapfile -t list < <(cases $p longer $kinds)
    asan before "${list[@]}"
done
asan before "Triple, method, longer"
run after "$KVC" 75 "$W/src" 0

# kvc NAME SED_SCRIPT ALLOWED_REGEX CASE...
kvc() {
    local name=$1 script=$2
    shift 2
    variant "$name" NSKeyValueAccessor.m "$script"
    run "$name" "$KVC" 75 "$S/$name" 1
    only "$name" "$@"
}

mapfile -t list < <(for p in method ivar "observed ivar"; do cases "$p" longer $all; done)
kvc m-nocheck 's/^    if (size > expected)$/    if (0)/' '.*, longer' "${list[@]}"
mapfile -t list < <(for p in method ivar "observed ivar"; do cases "$p" shorter $all; done)
kvc m-equal-only 's/^    if (size > expected)$/    if (size != expected)/' '.*, shorter' "${list[@]}"
kvc m-generic-method '/^            _NSCheckStructValueSize(value, size, key);$/d' 'Triple, method, longer' \
    "Triple, method, longer"
kvc m-generic-ivar "$(nth '^        _NSCheckStructValueSize(value, size, key);$' 1)" 'Triple, ivar, longer' \
    "Triple, ivar, longer"
mapfile -t list < <(cases "observed ivar" longer $all)
kvc m-observed "$(nth '^        _NSCheckStructValueSize(value, size, key);$' 2)" '.*, observed ivar, longer' "${list[@]}"
mapfile -t list < <(cases method longer $kinds)
kvc m-typed-method "$(nth '_NSCheckStructValueSize(value, sizeof(TYPE), key); \\$' 1)" '.*, method, longer' "${list[@]}"
mapfile -t list < <(cases ivar longer $kinds)
kvc m-typed-ivar "$(nth '_NSCheckStructValueSize(value, sizeof(TYPE), key); \\$' 2)" '.*, ivar, longer' "${list[@]}"
kvc m-malloc 's/calloc(1, size)/malloc(size)/' 'Triple, method, shorter' "Triple, method, shorter"
# an observed ivar goes through the generic setter for whatever TYPE_TO_IMP does not name
kvc m-nomemset '/^        memset(destination, 0, size);$/d' 'Triple, ivar, shorter|.*, observed ivar, shorter' \
    "Triple, ivar, shorter" "Triple, observed ivar, shorter"
kvc m-nil-ivar '/^static void _NSSetStructValueForKeyInIvar/,/^}/s/\[obj setNilValueForKey:key\];/(void)0;/' \
    'Triple, ivar, nil|.*, observed ivar, nil' "Triple, ivar, nil" "Triple, observed ivar, nil"

getters="rangeValue rectValue sizeValue pointValue CGPointValue CGRectValue CGSizeValue CGAffineTransformValue edgeInsetsValue pointerValue nonretainedObjectValue"
nsv_longer=()
nsv_shorter=()
for g in $getters; do nsv_longer+=("$g, longer"); nsv_shorter+=("$g, shorter"); done

run nsv-before "$NSV" 33 "$S/before" 1
# on the base -edgeInsetsValue does not zero its local, so its shorter case may fail or not
only nsv-before '.*, longer|edgeInsetsValue, shorter' "${nsv_longer[@]}"
# -CGAffineTransformValue gets no report: the case fails there by the missing exception only
mapfile -t list < <(printf '%s\n' "${nsv_longer[@]}" | grep -v '^CGAffineTransformValue,')
asan nsv-before "${list[@]}"
run nsv-after "$NSV" 33 "$W/src" 0

# nsv NAME FILE SED_SCRIPT ALLOWED_REGEX CASE...: FILE changed, the other one as fixed
nsv() {
    local name=$1 file=$2 script=$3
    shift 3
    mkdir -p "$S/$name"
    cp "$W/src/NSValue.m" "$W/src/NSDataCompletions.m" "$S/$name/"
    variant "$name" "$file" "$script"
    run "$name" "$NSV" 33 "$S/$name" 1
    only "$name" "$@"
}

nsv m-nsv-nocheck NSValue.m 's/^    if (length > size)$/    if (0)/' '.*, longer' "${nsv_longer[@]}"
nsv m-nsv-equal-only NSValue.m 's/^    if (length > size)$/    if (length != size)/' '.*, shorter' "${nsv_shorter[@]}"
# each getter on its own back to a bare -getValue:
for g in $getters; do
    f=NSValue.m
    [ $g != edgeInsetsValue ] || f=NSDataCompletions.m
    nsv "m-nsv-$g" $f "/)$g\$/,/^}/s/_NSGetStructValue(self, \\([^,]*\\), sizeof([^)]*));/[self getValue:\\1];/" \
        "$g, longer" "$g, longer"
done
rm -r "$TMPDIR"
echo ALL OK
