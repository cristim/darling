#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w calls.m -framework Foundation -framework AppKit -framework CoreGraphics -o calls || exit 1
run() { echo "== $*"; perl -e 'alarm shift; exec @ARGV' 20 ./calls "$@" < /dev/null 2>&1 | cut -c1-400; echo "status ${PIPESTATUS[0]}"; }
run chains
for a in "100 50 40 40" "100 50 200 100" "100 50 50 100" "100 50 100 50" "100 50 33.4 20.6" "50 100 40 40" "100 50 0 0" "100 50 -10 10" "0 0 40 40"; do run image $a; done
run desktop
run transit -1 400
exit 0
