#!/bin/bash
sw_vers; uname -m
clang -Wno-everything probes/madviserange.c -o madviserange 2>errors.txt || { echo NOT COMPILED; grep -oE "madviserange\.c:[0-9]+:[0-9]+: error" errors.txt; exit 0; }
perl -e 'alarm shift; exec @ARGV' 90 "$PWD/madviserange" 2>/dev/null; echo "exit $?"
exit 0
