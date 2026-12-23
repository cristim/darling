#!/bin/bash
sw_vers; uname -m
build() { clang -fblocks -framework CoreMedia -framework CoreFoundation "$1" -o "$2" 2>errors.txt || { echo NOT COMPILED; grep -oE "timebase[a-z0-9]*.c:[0-9]*:[0-9]*: error" errors.txt; return 1; }; }
build probes/timebasetimers.c timebasetimers || exit 1
perl -e 'alarm 240; exec @ARGV' ./timebasetimers >first.txt 2>/dev/null; e=$?
cat first.txt; echo "exit $e"
if ! grep -q 'immediately, rate 0' first.txt; then
	echo "##### the cases did not run; again without the calls on a NULL timebase"
	sed '/^#pragma clang diagnostic push/,/^#pragma clang diagnostic pop/{/NULL timebase: add/,/;$/d;}' probes/timebasetimers.c > timebase2.c
	build timebase2.c timebase2 && { perl -e 'alarm 240; exec @ARGV' ./timebase2 2>/dev/null; echo "exit $?"; }
fi
