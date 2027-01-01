#!/bin/sh
# Builds the probe against Apple's Foundation and runs each case in its own process with a time limit.
# Only lines our own program prints are shown.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fno-objc-arc -framework Foundation p.m -o "$out/p" > "$out/p.log" 2>&1; then
    echo "compile failed, at:"
    sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/p.log"
    exit 1
fi
for byEvent in 0 1; do
    for op in undo redo; do
        for next in end clear endclear in-undo in-redo; do
            echo "== $byEvent $op $next"
            perl -e 'alarm shift; exec @ARGV' 20 "$out/p" $byEvent $op $next > "$out/run.log" 2>&1
            status=$?
            grep -a '^p: ' "$out/run.log"
            echo "== exit $status"
        done
    done
done
