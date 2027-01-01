#!/bin/bash
# One program per case, so a case that does not compile loses only itself. Compiler output never
# reaches the log: only counts and line numbers of our own files do.
S="swiftc -w -parse-as-library -swift-version 5"
command -v xcrun > /dev/null && S="xcrun $S"
where() {
    echo "error lines: $(grep -c 'error:' "$1" || true)"
    grep -oE '[a-z-]+[.]swift:[0-9]+:[0-9]+: error' "$1" | sort -u || true
}
extra=()
for c in relative interval format; do
    rest=()
    for o in relative interval format; do [ "$o" = "$c" ] || rest+=("stub-$o.swift"); done
    if $S -typecheck common.swift "${rest[@]}" "cand-$c.swift" "only-$c.swift" > build.log 2>&1; then
        extra+=("cand-$c.swift")
    else
        echo "candidates $c: build failed"
        where build.log
        extra+=("stub-$c.swift")
    fi
done
for p in clock relative timer ranges intervals; do
    if $S common.swift "${extra[@]}" "case-$p.swift" -o "$p" > build.log 2>&1; then
        echo "case $p: built"
    else
        echo "case $p: build failed"
        where build.log
    fi
done
