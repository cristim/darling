#!/bin/bash
# Builds our SwiftData module (never Apple's) and runs the overlay's swiftdata tests against it.
set -uo pipefail
ulimit -c 0
ROOT=$PWD
SDK=$(xcrun --show-sdk-path)
xcrun swiftc --version 2>&1 | head -2
[ -d probe ] && (cd probe && bash run.sh)
common=(-swift-version 5 -enable-library-evolution -parse-as-library -wmo -module-name SwiftData -sdk "$SDK"
	-enable-experimental-feature ExtensionMacros -define-availability "SwiftStdlib 5.7:macOS 13.0")

# build <sources dir> <out dir>: the -enable-testing dylib and module
build() {
	mkdir -p "$2/modules" "$2/lib"
	perl -e 'alarm 400; exec @ARGV' xcrun swiftc "${common[@]}" -target x86_64-apple-macosx26.0 -enable-testing -emit-library -emit-module \
		-emit-module-path "$2/modules/SwiftData.swiftmodule" -Xlinker -install_name -Xlinker @rpath/SwiftDataTesting.dylib \
		"$1"/*.swift -o "$2/lib/SwiftDataTesting.dylib" > "$2/build.log" 2>&1
	local rc=$?
	grep -E 'error:' "$2/build.log" | sed "s|$ROOT/||" | head -30
	return $rc
}

# run_test <out dir> <test file>: status of building and running one test
run_test() {
	local bin=$1/$(basename "$2" .swift)
	perl -e 'alarm 240; exec @ARGV' xcrun swiftc -swift-version 5 -sdk "$SDK" -target x86_64-apple-macosx26.0 -I "$1/modules" "$2" "$1/lib/SwiftDataTesting.dylib" \
		-Xlinker -rpath -Xlinker "$1/lib" -o "$bin" > "$bin.build" 2>&1
	grep -E 'error:' "$bin.build" | sed "s|$ROOT/||" | head -20
	[ -x "$bin" ] || { echo "TESTBUILD FAILED $(basename "$2")"; return 99; }
	# Killed from outside: a test may replace or cancel an alarm of its own process.
	"$bin" > "$bin.log" 2>&1 &
	local pid=$!
	( sleep 60; kill -9 $pid ) > /dev/null 2>&1 &
	local watch=$!
	wait $pid
	rc=$?
	pkill -P $watch; kill $watch 2>/dev/null
	return $rc
}

build "$ROOT/SwiftData" "$ROOT/out" || { echo "BUILD FAILED"; exit 1; }
status=0
for t in "$ROOT"/tests/swiftdata*.swift; do
	n=$(basename "$t" .swift)
	: > "$ROOT/out/$n.log"
	run_test "$ROOT/out" "$t"; rc=$?
	echo "T+${SECONDS}s"; echo "RESULT $n rc=$rc ok=$(grep -c '^ok:' "$ROOT/out/$n.log") fail=$(grep -c '^FAIL' "$ROOT/out/$n.log")"
	grep -E '^(FAIL|PASS|LOADED|SKIP)|Fatal error' "$ROOT/out/$n.log" | sed "s/^/$n: /" | head -20
	[ $rc = 0 ] || status=1
	[ -x "$ROOT/out/$n" ] && echo "LINK $n: $(otool -L "$ROOT/out/$n" | tail -n +2 | grep -i swiftdata | tr -d '\t')"
done

for p in "$ROOT"/prefix/*; do
	[ -d "$p" ] || continue
	build "$p/SwiftData" "$p/out" || { echo "PREFIX $(basename "$p") BUILD FAILED"; status=1; continue; }
	for t in "$p"/tests/swiftdata*.swift; do
		n=$(basename "$t" .swift)
		: > "$p/out/$n.log"
		run_test "$p/out" "$t"; rc=$?
		echo "PREFIX $(basename "$p") $n rc=$rc ok=$(grep -c '^ok:' "$p/out/$n.log") fail=$(grep -c '^FAIL' "$p/out/$n.log")"
		grep -E '^FAIL|Fatal error' "$p/out/$n.log" | head -10
		[ $rc = 0 ] || status=1
	done
done

# Export names, from an arm64 build without testing, against the SDK's public .tbd.
mkdir -p "$ROOT/exp"
xcrun swiftc "${common[@]}" -target arm64-apple-macosx26.0 -O -emit-library "$ROOT"/SwiftData/*.swift -o "$ROOT/exp/SwiftData" > "$ROOT/exp/build.log" 2>&1 || status=1
# check-exports.py reads the arm64-macos lists; this SDK may name the arm64e slice only.
TBD=$SDK/System/Library/Frameworks/SwiftData.framework/Versions/A/SwiftData.tbd
grep -m1 '^ *targets:\|^targets:' "$TBD" | sed 's/^/TBDTARGETS /'
sed 's/arm64e-macos/arm64-macos/g' "$TBD" > "$ROOT/exp/SwiftData.tbd"
python3 "$ROOT/SwiftData/check-exports.py" "$ROOT/exp/SwiftData.tbd" \
	"$ROOT/exp/SwiftData" "$(xcrun -f nm)" --list > "$ROOT/exp/list.txt"
echo "EXPORTS $(head -1 "$ROOT/exp/list.txt")"
xcrun nm -gU "$ROOT/exp/SwiftData" | awk '{print $NF}' | grep -E 'DefaultStore' | while read -r s; do
	echo "EXPORT $(grep -qx "EXTRA $s" "$ROOT/exp/list.txt" && echo extra || echo listed) $s"; done
grep -E '^EXTRA' "$ROOT/exp/list.txt" | sort > "$ROOT/exp/extra.txt"
echo "EXTRAHASH $(wc -l < "$ROOT/exp/extra.txt") $(shasum "$ROOT/exp/extra.txt" | cut -c1-12)"
grep -E '^MISSING.*(12ModelContext|14ModelContainer|MigrationStage|SchemaMigrationPlan)' "$ROOT/exp/list.txt" | awk '{print $2}' | xcrun swift-demangle | sed 's/^.* ---> /MISS /'
grep -E '^MISSING.*DefaultStore' "$ROOT/exp/list.txt" | while read -r _ s; do echo "MISS $s"; done

[ -f mutate.py ] && { python3 mutate.py > mutants.txt || exit 1
	while IFS=$'\t' read -r name dir test; do
		# Leave before the job is cancelled, which would lose the log.
		[ $SECONDS -lt 2100 ] || { echo "MUTANT $name: not run, out of time"; status=1; continue; }
		if ! build "$dir" "$dir.out"; then echo "MUTANT $name: did not build"; status=1; continue; fi
		echo "T+${SECONDS}s mutant $name built"
		n=$(basename "$test" .swift)
		: > "$dir.out/$n.log"
		run_test "$dir.out" "$ROOT/tests/$test"; rc=$?
		if [ $rc = 0 ] || [ $rc = 99 ]; then echo "MUTANT $name: SURVIVED rc=$rc"; status=1
		else echo "MUTANT $name: killed rc=$rc fail=$(grep -c '^FAIL' "$dir.out/$n.log") $(grep -m2 -E '^FAIL|Fatal' "$dir.out/$n.log" | tr '\n' ' ' | cut -c1-150)"; fi
	done < mutants.txt; }
exit $status
