#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework Foundation -o p || exit 1
for m in l k p; do perl -e 'alarm 45; exec @ARGV' ./p $m > $m.txt 2>/dev/null & done; wait
cat l.txt k.txt p.txt
echo done
