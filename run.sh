#!/bin/sh
# Builds and runs each test against Apple's frameworks, each in its own process with a time limit.
# Only lines our own programs print are shown: no compiler or framework messages.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
for t in s x f c0 fq xq; do
    if ! clang -arch x86_64 -fno-objc-arc -framework Cocoa $t.m -o "$out/$t" > "$out/$t.log" 2>&1; then
        echo "== $t: compile failed, at:"
        sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/$t.log"
    fi
done
run() {
    limit=$1
    shift
    echo "== $*"
    t=$1
    shift
    [ -x "$out/$t" ] || return
    perl -e 'alarm shift; exec @ARGV' "$limit" "$out/$t" "$@" > "$out/run.log" 2>&1
    status=$?
    grep -a -E '^(FAIL|PASS|step:|ok  |looked |unwritable |close:|autosave error:|no saveToFile|q )' "$out/run.log"
    echo "== exit $status"
}
run 120 s
run 90 x
run 90 f
run 30 c0
run 60 fq
for way in timer close save; do
    for change in none older newer; do
        run 45 xq $way $change
    done
done
