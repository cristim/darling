#!/usr/bin/env bash
# Gestalt probe: fails on base, passes fixed, fails with the header fix reverted and with each mutation
# of Gestalt.cpp; and a program including only <CarbonCore/Gestalt.h> against the real basic-headers.
set -u
W=${DARLING_GESTALT:?}
H=src/frameworks/CoreServices/include/CarbonCore/Gestalt.h
C=src/frameworks/CoreServices/src/CarbonCore/Gestalt.cpp
export TMPDIR=${OUT:?}/tmp; mkdir -p "$TMPDIR"
D=$(mktemp -d "$TMPDIR/gestalt.XXXXXX"); trap 'rm -rf "$D"' EXIT
bad=0
tree() { # name -> copy of the fixed tree
	rm -rf "$D/$1"; mkdir -p "$D/$1/src/frameworks/CoreServices" "$D/$1/tests"
	cp -r "$W/src/frameworks/CoreServices/include" "$D/$1/src/frameworks/CoreServices/"
	ln -s "$W/basic-headers" "$D/$1/basic-headers"
	mkdir -p "$D/$1/$(dirname $C)"; cp "$W/$C" "$D/$1/$C"; cp "$W/tests/gestalt-system-version.rb" "$D/$1/tests/"
}
run() { # name want(pass|fail) pattern
	timeout 300 ruby "$D/$1/tests/gestalt-system-version.rb" "$D/$1" >"$D/$1.log" 2>&1; rc=$?
	if [ $rc = 0 ]; then got=pass; else got=fail; fi
	echo "== $1: exit $rc"; grep -m3 -E "$3" "$D/$1.log" | sed "s|$D|@|g" | cut -c1-200
	if [ $got != $2 ] || ! grep -qE "$3" "$D/$1.log"; then echo "UNEXPECTED $1"; sed "s|$D|@|g" "$D/$1.log" | tail -20 | cut -c1-300; bad=1; fi
}
tree base; git -C "$W" show 34d532058:$H > "$D/base/$H"; git -C "$W" show 34d532058:tests/gestalt-system-version.rb > "$D/base/tests/gestalt-system-version.rb"
run base fail "unknown type name|does not name a type"
tree fixed; run fixed pass "^PASS"
tree header-reverted; git -C "$W" show 34d532058:$H > "$D/header-reverted/$H"; run header-reverted fail "unknown type name"
mutate() { # name sed-expression pattern
	tree "$1"; sed -i "$2" "$D/$1/$C"
	if cmp -s "$W/$C" "$D/$1/$C"; then echo "UNEXPECTED $1: mutation did not apply"; bad=1; return; fi
	run "$1" fail "$3"
}
mutate m-saturate 's/(min > 9 ? 9 : min)/min/' "Assertion|regression"
mutate m-no-break '/fall into the architecture case/{n;s/break;/\/* no break *\//}' "Assertion|regression"
mutate m-kernel-release 's/"kern.osproductversion"/"kern.osrelease"/' "Assertion|regression"
printf '#include <CarbonCore/Gestalt.h>\nOSErr f(void) { SInt32 v; OSType t = gestaltSystemVersion; return Gestalt(t, &v); }\n' > "$D/only.c"
mkdir -p "$D/stub/sys"; printf '#include <stdint.h>\ntypedef long ssize_t;\ntypedef unsigned long size_t_stub;\n' > "$D/stub/sys/types.h"
for arch in x86_64 i386; do for lang in c c++; do for which in base fixed; do
	if clang -fsyntax-only -x $lang -target $arch-apple-macos10.13 -nostdlibinc -I"$D/stub" -I"$W/basic-headers" \
		-I"$D/$which/src/frameworks/CoreServices/include" "$D/only.c" >"$D/only.log" 2>&1; then got=pass; else got=fail; fi
	want=fail; [ $which = fixed ] && want=pass
	echo "only-Gestalt.h $which $arch $lang: $got"; grep -m1 error "$D/only.log" | sed "s|$D|@|g" | cut -c1-200
	[ $got = $want ] || { echo "UNEXPECTED"; bad=1; }
done; done; done
[ $bad = 0 ] && echo GESTALT-OK
exit $bad
