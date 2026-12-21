#!/bin/sh
# Guest test of libmecab.dylib. Build tests/src/nlp_mecab.cpp (the command is at its top), then run
# in the guest:  nlp_libs.sh <dir with the binary>
set -u
bin=$(cd "${1:?usage: nlp_libs.sh <dir with nlp_mecab>}" && pwd) || exit 2
work=$(mktemp -d) || exit 2
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 2
failures=0
for t in nlp_mecab; do
	DYLD_PRINT_LIBRARIES=1 "$bin/$t" 2>"$t.err" || failures=$((failures + 1))
	lib=/usr/lib/lib${t#nlp_}.dylib
	if grep -q "$lib" "$t.err"; then echo "PASS $t loaded $lib"; else echo "NOTE $t: dyld did not report $lib"; fi
done
[ "$failures" -eq 0 ]
