#!/bin/sh
# Builds and runs the probe against Apple's frameworks with a time limit. Only lines our own program prints are shown.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fobjc-arc -framework Cocoa q.m -o "$out/q" > "$out/q.log" 2>&1; then
    echo "== compile failed, at:"
    sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/q.log"
    exit 1
fi
perl -e 'alarm shift; exec @ARGV' 180 "$out/q" > "$out/run.log" 2>&1
status=$?
grep -a -E '^(R |step:| \|)' "$out/run.log"
echo "== exit $status"
