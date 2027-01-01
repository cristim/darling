#!/bin/sh
# Builds and runs the probe against Apple's frameworks, one process a file. Only lines our own program prints are shown.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fno-objc-arc -framework Foundation -framework PDFKit -framework CoreGraphics free.m -o "$out/free" > "$out/free.log" 2>&1; then
    echo "== compile failed, at:"
    sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/free.log"
    exit 1
fi
for f in *.pdf; do
    perl -e 'alarm shift; exec @ARGV' 30 "$out/free" "$f" > "$out/run.log" 2>&1
    status=$?
    grep -a '^free: ' "$out/run.log"
    echo "== $f exit $status"
done
