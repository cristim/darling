#!/bin/bash
sw_vers; uname -m
clang probes/spawnexc.c -o spawnexc 2>errors.txt || { echo NOT COMPILED; grep -oE 'spawnexc\.c:[0-9]+:[0-9]+: error' errors.txt; exit 0; }
perl -e 'alarm shift; exec @ARGV' 60 "$PWD/spawnexc" 2>/dev/null; echo "exit $?"
exit 0
