#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
r=0; for f in keys query; do clang -fno-objc-arc -w $f.m -framework Foundation -o $f || r=1; done
echo "== keys"; ./keys; echo "status $?"; echo "== query"; perl -e 'alarm 20; exec @ARGV' ./query supported; echo "status $?"
for i in 0 1 2 3 4 5 6; do perl -e 'alarm 20; exec @ARGV' ./query match $i; echo "status $?"; done; echo "== end"; exit $r
