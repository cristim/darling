#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w s.m -framework Foundation -o p || exit 1
echo "== i"; for k in $(seq 0 14) $(seq 20 32); do (perl -e 'alarm 6; exec @ARGV or exit 127' ./p $k > o$k 2>/dev/null; echo "status $?" >> o$k) & done; wait
for k in $(seq 0 14) $(seq 20 32); do echo "-- $k: $(grep -v 'status 0' o$k | tr '\n' ';')"; done; echo "== end"
