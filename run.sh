#!/bin/bash
sw_vers; uname -m
for n in spawn-exception-ports madvisehole; do
	echo "##### $n"
	clang probes/$n.c -o $n 2>errors.txt || { echo NOT COMPILED; grep -oE "$n\.c:[0-9]+:[0-9]+: error" errors.txt; continue; }
	perl -e 'alarm shift; exec @ARGV' 90 "$PWD/$n" 2>/dev/null; echo "exit $?"
done
exit 0
