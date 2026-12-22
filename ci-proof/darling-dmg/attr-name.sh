#!/usr/bin/env bash
# darling-dmg: the search key of an attribute lookup (branch fix/attribute-name-overflow on master).
. "$(dirname "$0")/../lib.sh"
need git g++ cmake ctest python3 pkg-config
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-dmg
base=585da3036bbb46dabcfe3cd06971461440b5561a
fix=2db311af19f720b1ce9438fc8544c028269d695f
tree darling-dmg $fix fix
tree darling-dmg $base before
git -C "$work/before" checkout -q $fix -- CMakeLists.txt test/hfs-btree-image.h test/test-hfs-attribute-name.cpp || exit 1
export UBSAN_OPTIONS=print_stacktrace=0 ASAN_OPTIONS=detect_leaks=0
san="-fsanitize=address,undefined -fno-sanitize-recover=all"

# configure <source> <build> <asan|plain|ndebug>; only ndebug compiles the assertions out
configure() {
	local flags=()
	case $3 in
		asan) flags=("-DCMAKE_CXX_FLAGS=-O1 -g1 $san" "-DCMAKE_EXE_LINKER_FLAGS=$san" "-DCMAKE_SHARED_LINKER_FLAGS=$san") ;;
		ndebug) flags=(-DCMAKE_BUILD_TYPE=RelWithDebInfo) ;;
	esac
	cmake -S "$1" -B "$2" -DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_CXX_STANDARD=17 "${flags[@]}" > "$2.configure.log" 2>&1 ||
		{ cat "$2.configure.log"; return 1; }
}
compile() { cmake --build "$1" -j4 "${@:2}" > "$1.build.log" 2>&1 || { grep -m20 -B3 'error' "$1.build.log"; return 1; }; }

sound="units-127 two-byte-127 surrogates-127"
long="units-128 units-254 units-300 two-byte-128 surrogates-128"

# cases <source> <mode> <before|after>: every case on its own, with what it reports. Before the
# change the long names must fail in every build, as the tree they are given cannot be searched.
cases() {
	configure "$work/$1" "$OUT/b" "$2" && compile "$OUT/b" --target HFSAttributeNameTest || return 1
	local c rc bad=0
	for c in $sound $long; do
		timeout 60 "$OUT/b/HFSAttributeNameTest" $c > "$OUT/$c.log" 2>&1
		rc=$?
		echo "case $c: exit $rc: $(grep -m1 -E '^(ok|FAIL)|ERROR: AddressSanitizer|runtime error|stack smashing|Assertion' "$OUT/$c.log" | sed 's/0x[0-9a-f]*/X/g;s/==[0-9]*==//;s|/home/runner/work/_temp/work/||g' | cut -c1-200)"
		case " $long " in
			*" $c "*)
				if [ "$3" = after ]; then [ $rc = 0 ] || bad=1
				else [ $rc != 0 ] || bad=1; fi ;;
			*) [ $rc = 0 ] || bad=1 ;;
		esac
	done
	return $bad
}
all_tests() { configure "$work/fix" "$OUT/b" "$1" && compile "$OUT/b" && ctest --test-dir "$OUT/b" --no-tests=error --timeout 300 --output-on-failure; }

code() { (cd "$1" && find . -name '*.o' | sort | xargs objdump -d --no-show-raw-insn | grep -v 'file format' | sha256sum); }

# mutate <file> <old> <new>: build the fixed tree, undo one change, rebuild in the same place,
# require other instructions and a failing test, restore
mutate() {
	local rc=1 clean
	configure "$work/fix" "$OUT/b" asan && compile "$OUT/b" --target HFSAttributeNameTest || return 1
	clean=$(code "$OUT/b")
	python3 -I -c 'import sys; p, old, new = sys.argv[1:]; s = open(p).read(); assert s.count(old) == 1, old; open(p, "w").write(s.replace(old, new))' "$work/fix/$1" "$2" "$3" || return 1
	if compile "$OUT/b" --target HFSAttributeNameTest; then
		if [ "$clean" != "$(code "$OUT/b")" ]; then
			echo "compiled code changed"
			timeout 120 "$OUT/b/HFSAttributeNameTest" > "$OUT/test.log" 2>&1
			rc=$?
			grep -E '^FAIL|ERROR: AddressSanitizer|runtime error|Assertion' "$OUT/test.log" | head -4
			echo "mutated test: exit $rc"
			[ $rc != 0 ]; rc=$?
		else
			echo "compiled code unchanged"
		fi
	fi
	git -C "$work/fix" checkout -q -- "$1" || return 1
	return $rc
}

for mode in asan plain ndebug; do
	job before-$mode cases before $mode before
	job after-$mode cases fix $mode after
done
job after-asan-all-tests all_tests asan
job after-plain-all-tests all_tests plain
attribute=src/HFSAttributeBTree.cpp
job mutation-early-return mutate $attribute 'return false; // no attribute has a name which its key cannot hold' ';'
job mutation-capacity-in-bytes mutate $attribute 'maxLength = sizeof(key.attrName) / sizeof(key.attrName[0]);' 'maxLength = sizeof(key.attrName);'
job mutation-boundary mutate $attribute 'if (length > maxLength)' 'if (length >= maxLength)'
job mutation-assertion mutate src/unichar.cpp 'assert(U_SUCCESS(error) || error == U_BUFFER_OVERFLOW_ERROR);' 'assert(U_SUCCESS(error));'
exit $status
