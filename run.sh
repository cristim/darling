#!/bin/sh
# Builds the probe against Apple's frameworks and runs each case in its own process with a time limit.
# Only lines our own program prints are shown: no compiler or framework messages.
cd "$(dirname "$0")" || exit 1
out=$(mktemp -d) || exit 1
if ! clang -arch x86_64 -fno-objc-arc -framework Cocoa p.m -o "$out/p" > "$out/p.log" 2>&1; then
    echo "== compile failed, at:"
    sed -n 's/^\(p\.m:[0-9]*:[0-9]*\): error:.*/\1/p' "$out/p.log"
    exit 1
fi
run() {
    echo "== $*"
    perl -e 'alarm shift; exec @ARGV' 30 "$out/p" "$@" > "$out/run.log" 2>&1
    status=$?
    grep -a '^p: ' "$out/run.log"
    echo "== exit $status"
}
for which in control cell both two-keys; do
    for input in mouse accessibility key program; do
        run slider $which $input
    done
done
for case in untouched same differs shared-same shared-differs click bound-same bound-differs \
    then-panel-set then-same-set then-well-set then-deactivated; do
    run well $case
done
