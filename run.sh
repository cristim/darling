#!/bin/bash
# prefix_setup of darlingserver: with the change, then with one part of it undone at a time
set -uo pipefail
bad=0
CXX=g++ sh ds/tests/run-host.sh prefix_setup > out.txt 2>&1; s=$?
cat out.txt; [ $s = 0 ] || { echo "UNEXPECTED: the change fails"; bad=1; }
m() {
	cp ds/src/prefix-setup.cpp keep.cpp
	python3 - "$2" "$3" <<'P' || { echo "mutation $1 does not apply"; bad=1; cp keep.cpp ds/src/prefix-setup.cpp; return; }
import sys
p='ds/src/prefix-setup.cpp'; t=open(p).read(); i=t.index('void mirrorEditedFiles'); h,b=t[:i],t[i:]
assert sys.argv[1] in b
open(p,'w').write(h+b.replace(sys.argv[1],sys.argv[2],1))
P
	if CXX=g++ sh ds/tests/run-host.sh prefix_setup > out.txt 2>&1; then echo "SURVIVED: $1"; bad=1; else echo "caught: $1"; grep -m3 -i fail out.txt; fi
	cp keep.cpp ds/src/prefix-setup.cpp
}
m2() { # the old way: a file that fills a gap is written under its final name
	cp ds/src/prefix-setup.cpp keep.cpp
	sed -i 's/if (!keepOwners) {/if (!keepOwners \&\& !onlyMissing) {/' ds/src/prefix-setup.cpp
	cmp -s keep.cpp ds/src/prefix-setup.cpp && { echo "mutation does not apply"; bad=1; }
	if CXX=g++ sh ds/tests/run-host.sh prefix_setup > out.txt 2>&1; then echo "SURVIVED: not staged"; bad=1; else echo "caught: not staged"; grep -m3 -i fail out.txt; fi
	cp keep.cpp ds/src/prefix-setup.cpp
}
m "no copy (as before)" 'keepOwners = false;' 'return;'
m "existing files are refreshed" 'onlyMissing = true;' 'onlyMissing = false;'
m "links are followed" 'O_DIRECTORY | O_NOFOLLOW' 'O_DIRECTORY'
m "no hosts" '"hosts", ' ''
m "no shells" ', "shells"' ''
m2
exit $bad
