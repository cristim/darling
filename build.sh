#!/bin/bash
# One program per case, so a case that does not compile loses only itself. Compiler output never
# reaches the log: only counts and line numbers of our own files do.
S="swiftc -suppress-warnings -parse-as-library -swift-version 5"
command -v xcrun > /dev/null && S="xcrun $S"
# The kind of a failure, as yes/no answers to our own guesses. No part of a message is printed.
where() {
    echo "error lines: $(grep -c 'error:' "$1" || true), log lines: $(wc -l < "$1" | tr -d ' ')"
    grep -oE '[a-z0-9-]+[.]swift:[0-9]+:[0-9]+: error' "$1" | sort -u || true
    for g in '^error:' '^<unknown>:0: error' '[.]swiftinterface:[0-9]' '[.]h:[0-9]' '[.]swift:[0-9]' 'module' \
        'SDK' 'toolchain' 'target' 'type-check' 'main' 'isolat' 'unavailable' 'plugin' 'macro' 'crash\|stack dump'; do
        if grep 'error' "$1" | grep -qi -- "$g"; then echo "  an error line matches $g"; fi
    done
}
# Controls from the smallest program up, to tell a broken invocation from our own mistake.
control() {
    printf '%s\n' "$2" > control.swift
    if $3 -typecheck control.swift > build.log 2>&1; then
        echo "control $1: ok"
    else
        echo "control $1: failed rc=$?"
        where build.log
    fi
}
plain="swiftc"
command -v xcrun > /dev/null && plain="xcrun swiftc"
control bare 'print(1)' "$plain"
control foundation 'import Foundation' "$plain"
control appkit 'import AppKit' "$plain"
control swiftui 'import SwiftUI' "$plain"
control flags "import SwiftUI" "$S"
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
