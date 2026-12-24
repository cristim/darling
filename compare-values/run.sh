#!/usr/bin/env bash
# feat/compare-values: the new tests on the old sources, then every suite on the new ones, then mutation probes.
R=$(cd "$(dirname "$0")" && pwd); B=$R/out; S=$R/src; L=$B/logs; SW=swift
hold() { :; }; cap() { "$@"; }
mkdir -p "$L" "$B/new" "$B/fixed"; cp -r "$R/old" "$B/old"; cp -r "$S/Sources" "$B/new/"; cp -r "$S/Sources" "$B/fixed/"
C=Sources/OpenAttributeGraphCxx/Comparison/OAGComparison.cpp
build() { hold; (cd "$S" && cap timeout 2400 "$SW" build --build-tests --scratch-path "$B/b" -j 2) > "$L/$1.build" 2>&1; local rc=$?; echo "== $1 build rc=$rc $(date +%T)"; [ $rc = 0 ] || grep -E 'error:' "$L/$1.build" | head -25; return $rc; }
t() { hold; (cd "$S" && cap timeout 300 "$SW" test --skip-build --scratch-path "$B/b" --filter "$2") > "$L/$1.run" 2>&1; echo "$1 rc=$?"; grep -E 'recorded an issue|Test run with|Fatal error|signal code|error: ' "$L/$1.run" | cut -c1-220 | awk '!s[$0]++' | head -${N:-4}; }
put() { cp -r "$1/." "$S/Sources/"; find "$S/Sources" -type f -exec touch {} +; }
if [ "$1" != new ]; then put "$B/old/Sources"; build old && N=80 t old CompareValues; fi
put "$B/new/Sources"; build new || exit 1; N=20 t new CompareValues; N=20 t new-all '.*'
[ "$1" = new ] && exit 0
probe() { put "$B/new/Sources"; python3 -I - "$S/$2" "${@:3}" <<'P' || { echo "probe $1: text not found"; return; }
import sys
p, *pairs = sys.argv[1:]; t = open(p).read()
for a, b in zip(pairs[::2], pairs[1::2]):
    if t.count(a) != 1: sys.exit(1)
    t = t.replace(a, b)
open(p, 'w').write(t)
P
  build "probe-$1" && t "probe-$1" CompareValues; }
M=Sources/OpenAttributeGraphCxx/Runtime/metadata.cpp
probe padding $C 'layout.kind = plain ? Layout::Kind::Bytes : Layout::Kind::Fields;' 'layout.kind = Layout::Kind::Bytes;'
probe enum-case $C 'if (tag != type->vw_getEnumTag(b)) {' 'if (false) {'
probe nested-mode $C 'layout_for(member.type, layout.mode)' 'layout_for(member.type, OAGComparisonModeBitwise)'
probe nested-override $C 'effective_mode = found->second;' 'if (std::getenv("OAG_PROBE")) effective_mode = found->second;' \
  'return layout_for(reinterpret_cast<const metadata *>(type_id),
                      clamped_mode(options & OAGComparisonOptionsComparisonModeMask));' 'auto type = reinterpret_cast<const metadata *>(type_id);
    auto mode = clamped_mode(options & OAGComparisonOptionsComparisonModeMask);
    Cache &cache = Cache::shared();
    if (auto found = cache.overrides.find(type->descriptor()); found != cache.overrides.end()) mode = found->second;
    return layout_for(type, mode);'
probe cache-mode $C 'uintptr_t key = reinterpret_cast<uintptr_t>(type) | mode;' 'uintptr_t key = reinterpret_cast<uintptr_t>(type);'
probe weak $C 'member.strong ? layout_for' 'true ? layout_for'
probe no-release $C '        if (_case.indirect) {
            swift_release' '        if (true) {} else if (_case.indirect) {
            swift_release'
probe no-box-release $C 'swift_release(*static_cast<HeapObject **>(_buffer));' ';'
probe no-projection $C 'type->vw_destructiveProjectEnumData(copy);' ';'
probe no-copyable $C 'if (!type->is_copyable()) {' 'if (false) {'
probe no-descriptor-test $M 'if (inverted == nullptr || !inverted->containsCopyable()) {' 'if (true) {'
probe no-optional-branch $M 'return contains_metatype(words[optional->getDescription()->getGenericArgumentOffset()]);' 'return false;'
probe no-clamp $C 'cache.overrides[descriptor] = clamped_mode(mode);' 'cache.overrides[descriptor] = mode;'
probe no-isolation $C '!layout.isolation.empty() &&' 'false &&'
probe no-c-check $M '"__C") == 0;' '"__none") == 0;'
probe no-metatype $M 'if (type != nullptr && contains_metatype(type)) {' 'if (false) {'
probe no-copyable-flag $M 'if (!getValueWitnesses()->flags.isCopyable()) {' 'if (false) {'
probe no-argument-walk $M 'if (parameter.hasKeyArgument() && !(*arguments++)->is_copyable()) {' 'if (parameter.hasKeyArgument() && !(*arguments++)->getValueWitnesses()->flags.isCopyable()) {'
probe no-value-refusal $M 'if (flags.hasTypePacks() || flags.hasValues()) {' 'if (false) {'
put "$B/new/Sources"; echo finished
