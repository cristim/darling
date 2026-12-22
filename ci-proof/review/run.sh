#!/usr/bin/env bash
# mdfind and request header tests. usage: run.sh <mdfind tree> <cfnetwork tree> <cfnetwork before the branch>
set -u
H=$(cd "$(dirname "$0")" && pwd); M=$1 C=$2 B=$3 T=$(mktemp -d); bad=0
fail() { echo "UNEXPECTED: $*"; bad=1; }
echo "tested mdfind $(git -C "$M" rev-parse HEAD), cfnetwork $(git -C "$C" rev-parse HEAD), base $(git -C "$B" rev-parse HEAD)"; ${CC:-cc} --version | head -1
result() { # name pass|fail rc log
	s=$(grep -E '^[0-9]+ checks, [0-9]+ failures' "$4")
	[ -n "$s" ] || { fail "$1: did not run (rc=$3)"; tail -20 "$4"; return; }
	if [ "$2" = pass ]; then [ "$3" = 0 ] && ! grep -q '^SKIP' "$4" || { fail "$1"; cat "$4"; }; else [ "$3" = 1 ] || fail "$1: survived"; fi
	echo "$1: rc=$3 $s"; grep -m2 '^FAIL' "$4"
}
echo "== mdfind"; sh "$M/tests/mdfind-host.sh" > "$T/after" 2>&1; result after pass $? "$T/after"
mut() { # name old new
	mkdir -p "$T/$1/tests" "$T/$1/src/mdfind"; cp "$M"/tests/mdfind-host* "$T/$1/tests/"; cp "$M/src/CMakeLists.txt" "$T/$1/src/"; cp "$M"/src/mdfind/* "$T/$1/src/mdfind/"
	python3 -I -c 'import sys
p,a,b=sys.argv[1:]; s=open(p).read()
if a not in s: sys.exit(1)
open(p,"w").write(s.replace(a,b,1))' "$T/$1/src/mdfind/mdfind.c" "$2" "$3" || { fail "$1: not applied"; return; }
	sh "$T/$1/tests/mdfind-host.sh" > "$T/$1.log" 2>&1; result "$1" fail $? "$T/$1.log"
}
c1=$'\tif (print_count) {\n'
mut no-result-is-an-error "$c1" $'\tif (!bundle_count)\n\t\tcomplain(wanted_identifier, "not found");\n'"$c1"
mut incomplete-is-ignored 'return incomplete ? 1 : 0;' 'return 0;'
mut incomplete-ignored-if-empty 'return incomplete ? 1 : 0;' 'return incomplete && bundle_count ? 1 : 0;'
mut count-always 'if (!incomplete)' 'if (1)'
mut count-zero-hidden 'if (!incomplete)' 'if (!incomplete && bundle_count)'
mut count-zero-shown-if-incomplete 'if (!incomplete)' 'if (!incomplete || !bundle_count)'
mut bad-plist-ignored 'if (found < 0)' 'if (0)'
mut unreadable-directory-ignored 'case FTS_DNR:' ''
mut host-root-by-inode 'if (have_host && ' 'if (have_host && 0 && '
echo "== request headers"
hdr() { python3 -I "$H/extract.py" headers "$2/src/URL" "$T/$1.c" ${3:-} && cc -O2 -w -o "$T/$1.bin" "$T/$1.c" || return 200; timeout 10 "$T/$1.bin" > "$T/$1.out" 2>&1; }
hdr h-after "$C"; r=$?; cat "$T/h-after.out"; [ $r = 0 ] || fail "after: rc=$r"
hdr h-before "$B"; r=$?; echo "-- before: rc=$r"; cat "$T/h-before.out"; [ $r != 0 ] && [ $r -lt 200 ] || fail "before: rc=$r"
for m in $(python3 -I "$H/extract.py" --list headers -); do hdr "h-$m" "$C" "$m"; r=$?
	if [ $r = 0 ] || [ $r -ge 200 ]; then fail "header mutation $m: rc=$r"; else echo "header mutation $m caught (rc=$r): $(grep -m1 -E 'FAIL|Assert' "$T/h-$m.out")"; fi; done
rm -rf "$T"; [ $bad = 0 ] && echo "VERDICT: PASS" || echo "VERDICT: FAIL"; exit $bad
