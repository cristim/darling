#!/bin/sh
# Builds the probe against Apple's frameworks and runs each case in its own process with a time limit.
# Only lines our own program prints are shown.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fno-objc-arc -framework Cocoa p.m -o "$out/p" > "$out/p.log" 2>&1; then
    echo "compile failed, at:"
    sed -n 's/^\([a-z0-9]*\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/p.log"
    exit 1
fi
run() {
    echo "== $*"
    perl -e 'alarm shift; exec @ARGV' 20 "$out/p" "$@" > "$out/run.log" 2>&1
    status=$?
    grep -a '^p: ' "$out/run.log"
    echo "== exit $status"
}
for who in default own; do
    for result in ok fail; do
        for stack in open closed redo; do
            run revert $who $result url $stack
        done
        run revert $who $result saved closed
    done
    run revert $who cancel url closed
    run revert $who ok url during
    run revert $who ok url groups
    run revert $who fail url groups
done
run untouched ok
run untouched fail
for byEvent in 0 1; do
    for depth in 1 2; do
        run manager $byEvent $depth
    done
done
