#!/bin/bash
sw_vers; uname -m
go() { # name, extension, seconds, flags
	local n=$1 x=$2 t=$3; shift 3
	echo "##### $n"
	clang "$@" probes/$n.$x -o $n 2>errors.txt || { echo NOT COMPILED; grep -oE "$n\.$x:[0-9]+:[0-9]+: error" errors.txt; return; }
	perl -e 'alarm shift; exec @ARGV' $t ./$n 2>/dev/null; echo "exit $?"
}
go coremedia_timebase_timers c 120 -fblocks -framework CoreMedia -framework CoreFoundation
go timebasetimers2 c 120 -fblocks -framework CoreMedia -framework CoreFoundation
case $(sw_vers -productVersion) in 26.*) go badurl2 m 480 -fno-objc-arc -framework AppKit -framework CoreServices;; esac
exit 0
