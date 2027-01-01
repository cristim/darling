#!/bin/sh
# Builds and runs each probe against Apple's framework, each in its own process with a time limit.
# Only lines our own programs print are shown: no compiler or framework messages.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
for t in base perform value action identifier confirm; do
    echo "== $t"
    mkdir "$out/$t" && cp common.swift "$out/$t/common.swift" && cp $t.swift "$out/$t/main.swift" || exit 1
    if ! xcrun swiftc -target x86_64-apple-macos15.0 "$out/$t/common.swift" "$out/$t/main.swift" -o "$out/$t/probe" > "$out/$t.log" 2>&1; then
        echo "p: not exposed (compile failed at: $(sed -n 's/^.*\/\([a-z]*\.swift:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/$t.log" | tr '\n' ' '))"
        continue
    fi
    perl -e 'alarm shift; exec @ARGV' 10 "$out/$t/probe" > "$out/run.log" 2>&1
    status=$?
    grep -a '^p: ' "$out/run.log"
    echo "== exit $status"
done
