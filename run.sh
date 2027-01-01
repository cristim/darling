#!/bin/sh
# Builds and runs the probe against Apple's frameworks. Only lines our own program prints are shown.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fno-objc-arc -framework Foundation -framework PDFKit -framework CoreGraphics perm.m -o "$out/perm" > "$out/perm.log" 2>&1; then
    echo "== compile failed, at:"
    sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/perm.log"
    exit 1
fi
perl -e 'alarm shift; exec @ARGV' 120 "$out/perm" > "$out/run.log" 2>&1
status=$?
grep -a -E '^(const |doc |unlock |== |PASS)' "$out/run.log"
echo "== exit $status"
