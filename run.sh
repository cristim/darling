#!/bin/bash
sw_vers
cd probes
echo "##### natural"
clang -O2 -w -fobjc-arc -framework Foundation probe-measurement-natural.m -o ../n.bin 2>/dev/null || { echo NOT COMPILED; exit 1; }
../n.bin 2>&1
echo "exit $?"
