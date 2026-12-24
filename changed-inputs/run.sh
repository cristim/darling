#!/usr/bin/env bash
# fix/changed-inputs: the new tests on the old sources (each must fail), then every suite on the fix, then probes.
R=$(cd "$(dirname "$0")" && pwd); B=$R/out; S=$R/src; L=$B/logs; SW=swift
hold() { :; }; cap() { "$@"; }
mkdir -p "$L" "$B/new" "$B/fixed"; cp -r "$R/old" "$B/old"; cp -r "$S/Sources" "$B/new/"; cp -r "$S/Sources" "$B/fixed/"
C=Sources/OpenAttributeGraphCxx/Attribute/OAGAttribute.cpp
build() { hold; (cd "$S" && cap timeout 2400 "$SW" build --build-tests --scratch-path "$B/b" -j 2) > "$L/$1.build" 2>&1; local rc=$?; echo "== $1 build rc=$rc $(date +%T)"; [ $rc = 0 ] || grep -E 'error:' "$L/$1.build" | head -15; return $rc; }
t() { hold; (cd "$S" && cap timeout 180 "$SW" test --skip-build --scratch-path "$B/b" --filter "$2") > "$L/$1.run" 2>&1; echo "$1 rc=$?"; grep -E 'recorded an issue|Test run with|Fatal error|signal code|error: ' "$L/$1.run" | cut -c1-220 | awk '!s[$0]++' | head -${N:-8}; }
put() { cp -r "$1/." "$S/Sources/"; find "$S/Sources" -type f -exec touch {} +; }
TESTS=$(awk '/@Test/{f=1} f && /func /{sub(/.*func /, ""); sub(/[(<].*/, ""); print; f=0}' "$S/Tests/OpenAttributeGraphShimsTests/ChangedInputTests.swift")
put "$B/old/Sources"; build old && for n in $TESTS; do t "old-$n" "ChangedInputTests/$n"; done
put "$B/fixed/Sources"; build fixed || exit 1; N=20 t fixed-new ChangedInputTests; N=20 t fixed-all '.*'
probe() { put "$B/fixed/Sources"; python3 -I - "$S/$C" "$2" "$3" <<'P' || { echo "probe $1: text not found"; return; }
import sys
p,a,b=sys.argv[1:]; t=open(p).read()
if t.count(a)!=1: sys.exit(1)
open(p,'w').write(t.replace(a,b))
P
  build "probe-$1" && t "probe-$1" ChangedInputTests; }
probe same-update 'if (update != ownerUpdate) {' 'if (true) {'
probe no-generation '        ++entry->generation;
        entry->needsEvaluation = entry->external;' '        entry->needsEvaluation = entry->external;'
probe no-rerun '        entry->needsEvaluation = entry->external;' ''
probe exclusion 'if (std::find(excluded_inputs, excluded_inputs + count, observer->readAs) != excluded_inputs + count) continue;' ''
probe read-as '((*cursor)->owner != owner || (*cursor)->readAs != readAs)' '(*cursor)->owner != owner'
probe dependency-as 'get_value(dependency, readAs, options, dependencyType);' 'get_value(dependency, dependency, options, dependencyType);'
probe parent-as 'get_value(parent, readAs, options, parentType);' 'get_value(parent, parent, options, parentType);'
probe unread 'if (!observer->added && observer->update != owner->previousUpdate && observer->update != owner->update) continue;' ''
probe no-added 'if (!observer->added && observer->update' 'if (observer->update'
probe dead-subgraph 'if (entry->subgraphInvalid) continue;
        for (auto *observer' 'for (auto *observer'
probe counts-as-read 'get_value(entry->id, OAGAttributeNil, 0,' 'get_value(entry->id, observer->readAs, 0,'
probe not-up-to-date 'get_value(entry->id, OAGAttributeNil, 0, reinterpret_cast<OAGTypeID>(entry->type));' ''
probe used-up 'if (observer->added) {' 'if (false) {'
probe external 'entry->ruleIndex != 0 && !entry->external' 'entry->ruleIndex != 0'
put "$B/fixed/Sources"; echo finished
