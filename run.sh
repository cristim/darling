#!/bin/bash
# Builds our ModelCatalog (never Apple's) for both slices, compares its exports with names.txt and runs the test.
set -uo pipefail
ulimit -c 0
SDK=$(xcrun --show-sdk-path)
xcrun swiftc --version 2>&1 | head -2
status=0
for arch in arm64 x86_64; do
	out=out/$arch
	mkdir -p $out
	xcrun swiftc -swift-version 5 -enable-library-evolution -parse-as-library -O -wmo -module-name ModelCatalog -sdk "$SDK" \
		-target $arch-apple-macosx26.0 -emit-library -emit-module -emit-module-path $out/ModelCatalog.swiftmodule \
		-Xlinker -install_name -Xlinker @rpath/ModelCatalogTesting.dylib ModelCatalog.swift -o $out/ModelCatalogTesting.dylib > $out/build.log 2>&1 \
		|| { echo "BUILD FAILED $arch"; grep -E 'error:' $out/build.log | head -30; exit 1; }
	grep -E 'warning:|error:' $out/build.log | head -20 | sed "s/^/R $arch /"
	xcrun nm -gU $out/ModelCatalogTesting.dylib | awk '{print $NF}' | sed 's/^_//' | sort > $out/exports.txt
	sort names.txt > $out/names.txt
	echo "R $arch EXPORTS total=$(wc -l < $out/exports.txt) wanted=$(wc -l < $out/names.txt) present=$(comm -12 $out/names.txt $out/exports.txt | wc -l)"
	comm -23 $out/names.txt $out/exports.txt | sed "s/^/R $arch MISSING /"
	[ -z "$(comm -23 $out/names.txt $out/exports.txt)" ] || status=1
	xcrun swiftc -swift-version 5 -sdk "$SDK" -target $arch-apple-macosx26.0 -I $out modelcatalog.swift $out/ModelCatalogTesting.dylib \
		-Xlinker -rpath -Xlinker "$PWD/$out" -o $out/test > $out/test.build 2>&1
	grep -E 'error:' $out/test.build | head -20
	if [ -x $out/test ]; then
		perl -e 'alarm 60; exec @ARGV' $out/test > $out/test.log 2>&1
		rc=$?
		echo "R $arch RESULT rc=$rc ok=$(grep -c '^ok:' $out/test.log) fail=$(grep -c '^FAIL' $out/test.log)"
		grep -E '^(FAIL|PASS)|Fatal error' $out/test.log | sed "s/^/R $arch /"
		[ $rc = 0 ] || status=1
	else
		echo "TESTBUILD FAILED $arch"; status=1
	fi
done
exit $status
