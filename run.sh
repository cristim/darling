#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w s.m -framework Foundation -o p || exit 1
echo "== i"; for k in 0 1 2 3 4 5 6; do for s in "" sudo; do echo "-- case $k $s"; $s perl -e 'alarm 8; exec @ARGV or exit 127' ./p $k 2>&1 | head -40; e=${PIPESTATUS[0]}; [ $e = 0 ] || echo "status $e"; done; done; echo "== end"
