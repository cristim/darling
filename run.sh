#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1; ulimit -c 0
clang -fno-objc-arc -w g.m -framework Cocoa -o p || exit 1
echo "== i"
for k in $(seq 0 39); do (perl -e 'alarm 20; exec @ARGV or exit 127' ./p $k > o$k 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $k status $e" >> o$k) & [ $((k % 8)) = 7 ] && wait; done; wait
for k in $(seq 0 39); do cat o$k; done; echo "== end"
