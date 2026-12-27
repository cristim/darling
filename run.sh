#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w v.m -framework Foundation -o v || exit 1
one() { perl -e 'alarm 15; exec @ARGV' ./v $1 $2 2>/dev/null; e=$?; [ $e = 0 ] || echo "case $1 $2 status $e"; }
echo "== v"; for n in -1 0 1 2 5 10 15 20 30 50; do one 0 $n; done; for n in 0 59 3661 47220; do one 1 $n; done; for k in 2 3 4 5 6 8; do one $k 0; done; one 7 100; echo "== end"
