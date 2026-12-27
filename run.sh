#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w s.m -framework Foundation -o p || exit 1
echo "== i"; csrutil status; for k in 0 1; do for t in 0 1 2 3; do for s in "" sudo; do echo "-- create form $k type $t $s"; $s perl -e 'alarm 8; exec @ARGV or exit 127' ./p $k $t 2>&1 | head -12; e=${PIPESTATUS[0]}; [ $e = 0 ] || echo "status $e"; done; done; done; echo "== end"
