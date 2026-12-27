#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w -include objc/runtime.h own.m -framework AppKit -o own || exit 1
run() { echo "== $*"; perl -e 'alarm shift; exec @ARGV' 20 ./own "$@" 2>&1 < /dev/null; echo "status $?"; }
run own; run size 40 0; run size 0 40; run size -10 10; run size 10 -10; run size -10 -10; run size -200 10; run null; run screen
exit 0
