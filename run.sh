#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0; clang -w -fno-objc-arc u.m -framework AppKit -framework ApplicationServices -o u || exit 1
for i in 0 1 2 3; do (perl -e 'alarm 25; exec @ARGV or exit 127' ./u $i > o$i 2>/dev/null; echo "case $i status $?" >> o$i) & done; wait
for i in 4 5; do perl -e 'alarm 45; exec @ARGV or exit 127' ./u $i > o$i 2>/dev/null; echo "case $i status $?" >> o$i; done
echo "== i"; for i in 0 1 2 3 4 5; do cat o$i; done; echo "== end"
