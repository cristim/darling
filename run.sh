#!/bin/bash
sw_vers; uname -m
for f in intaglio-ae.c fadeprocess.c; do
	n=${f%.*}; echo "##### $n"
	clang -Wno-everything probes/$f -o $n -framework ApplicationServices -framework CoreServices 2>errors.txt || { echo NOT COMPILED; grep -oE "$n\.[cm]:[0-9]+:[0-9]+: error" errors.txt; grep -oE '"_[A-Za-z0-9]+", referenced' errors.txt; continue; }
	perl -e 'alarm shift; exec @ARGV' 90 "$PWD/$n" 2>/dev/null; echo "exit $?"
done
exit 0
