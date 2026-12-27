#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0
clang -w newscore.m -framework Foundation -o newscore || exit 1
echo "== newscore"; perl -e 'alarm 60; exec @ARGV' ./newscore || bad=1
clang -w -dynamiclib -fvisibility=hidden mine/*.m -framework Foundation -o mine.dylib || exit 1
for p in geo geo1; do
	clang -w $p.m -framework Foundation -o $p || exit 1
	LIB=/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore ./$p > apple.txt 2>&1
	LIB=$PWD/mine.dylib ./$p > mine.txt 2>&1
	echo "== $p lines $(wc -l < apple.txt) $(wc -l < mine.txt), differences:"; diff apple.txt mine.txt
done
echo "== end"
exit $bad
