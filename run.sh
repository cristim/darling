#!/bin/sh
# Builds and runs each test against Apple's frameworks, each in its own process with a time limit.
# Only lines our own programs print are shown: no compiler or framework messages.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
for t in s x c0 wg; do
    if ! clang -arch x86_64 -fno-objc-arc -DON_MACOS -framework Cocoa $t.m -o "$out/$t" > "$out/$t.log" 2>&1; then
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
    grep -a -E '^(FAIL|PASS|step:|ok  |looked |unwritable |close:|autosave error:|save over|close over|title: )' "$out/run.log"
    echo "== exit $status"
}
run 180 s
run 120 x
run 30 c0
run 30 wg
