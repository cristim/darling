#!/bin/bash
sw_vers; uname -m
for p in badopen badlaunch; do
	echo "##### $p"
	clang -fno-objc-arc -framework AppKit -framework CoreServices probes/$p.m -o $p 2>errors.txt || { echo NOT COMPILED; grep -o "$p.m:[0-9]*:[0-9]*: error" errors.txt; continue; }
	perl -e 'alarm 480; exec @ARGV' ./$p 2>/dev/null; echo "exit $?"
done
