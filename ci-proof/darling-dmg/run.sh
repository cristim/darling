#!/usr/bin/env bash
# darling-dmg: misaligned loads in the HFS+ B-tree (branch fix/btree-misaligned-load).
. "$(dirname "$0")/../lib.sh"
need git g++ cmake ctest python3 pkg-config curl
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-dmg
base=a754d5dda0b0d2859fcfd43364434a669286014b
fix=cc4cb8c9c6059cd605ae693a160015bd7c361d7e
tree darling-dmg $base base
tree darling-dmg $fix fix
tree darling-dmg $base before
git -C "$work/before" checkout -q $fix -- CMakeLists.txt test/test-hfs-btree-alignment.cpp || exit 1
export UBSAN_OPTIONS=print_stacktrace=0
san="-fsanitize=undefined -fno-sanitize-recover=all"

# configure <source> <build> <plain|ubsan>
configure() {
	local flags=()
	[ "$3" = ubsan ] && flags=("-DCMAKE_CXX_FLAGS=$san" "-DCMAKE_EXE_LINKER_FLAGS=$san" "-DCMAKE_SHARED_LINKER_FLAGS=$san")
	cmake -S "$1" -B "$2" -DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_STANDARD=17 "${flags[@]}" > "$2.configure.log" 2>&1 ||
		{ cat "$2.configure.log"; return 1; }
}
compile() { cmake --build "$1" -j4 "${@:2}" > "$1.build.log" 2>&1 || { grep -m20 -B3 'error' "$1.build.log"; return 1; }; }
alignment() { ctest --test-dir "$1" --no-tests=error --output-on-failure -R HFSBTreeAlignment; }

# the test must fail and report a misaligned load
must_report() {
	alignment "$1" > "$OUT/test.log" 2>&1
	local rc=$?
	cat "$OUT/test.log"
	[ $rc != 0 ] && grep -q 'load of misaligned address' "$OUT/test.log"
}

before_ubsan() { configure "$work/before" "$OUT/b" ubsan && compile "$OUT/b" --target HFSBTreeAlignmentTest && must_report "$OUT/b" && grep -q 'HFSBTree.cpp:120' "$OUT/test.log"; }
# all tests, the new one included
all_tests() { configure "$work/$1" "$OUT/b" "$2" && compile "$OUT/b" && ctest --test-dir "$OUT/b" --no-tests=error --timeout 300 --output-on-failure; }
before_plain() { configure "$work/before" "$OUT/b" plain && compile "$OUT/b" --target HFSBTreeAlignmentTest && alignment "$OUT/b"; }

# mutate <old> <new>: undo one copy in the fixed tree, expect the report, restore
mutate() {
	local f=$work/fix/src/HFSBTreeNode.h
	python3 -I -c 'import sys; p, old, new = sys.argv[1:]; s = open(p).read(); assert s.count(old) == 1, old; open(p, "w").write(s.replace(old, new))' "$f" "$1" "$2" || return 1
	configure "$work/fix" "$OUT/b" ubsan && compile "$OUT/b" --target HFSBTreeAlignmentTest && must_report "$OUT/b"
	local rc=$?
	git -C "$work/fix" checkout -q -- src/HFSBTreeNode.h || return 1
	return $rc
}

job before-ubsan-reports before_ubsan
job before-plain-passes before_plain
job after-ubsan-all-tests all_tests fix ubsan
job after-plain-all-tests all_tests fix plain
job mutation-node-number mutate 'memcpy(&child, getRecordData<char>(recordIndex), sizeof(child));' 'child = *getRecordData<uint32_t>(recordIndex);'
job mutation-key-length mutate 'memcpy(&keyLength, keyPtr, sizeof(keyLength));' 'keyLength = *reinterpret_cast<uint16_t*>(keyPtr);'

# The darling#960 image, where the report was first seen: read every file before and after.
image() {
	local url='https://download.sublimetext.com/Sublime%20Text%20Build%203211.dmg' img=$OUT/sublime.dmg t
	local pin=531c84e24983927c59dc0c5611f605776f917d1c516af80c69c09ea232d24e01
	curl -sSfL --max-filesize 20000000 --max-time 600 -o "$img" "$url" || return 1
	echo "$pin  $img" | sha256sum -c - || return 1
	for t in base fix; do
		configure "$work/$t" "$OUT/$t" ubsan || return 1
		# the reports of the two trees are wanted in full, so do not stop at the first one
		cmake "$OUT/$t" "-DCMAKE_CXX_FLAGS=-fsanitize=undefined" > /dev/null && compile "$OUT/$t" --target dmg || return 1
		g++ -std=c++17 -O1 -g1 -fsanitize=undefined -I"$work/$t/src" $(pkg-config --cflags libxml-2.0) "$ci/darling-dmg/run-table/walk.cpp" \
			-o "$OUT/walk-$t" -L"$OUT/$t" -ldmg -lcrypto "-Wl,-rpath,$OUT/$t" || return 1
		"$OUT/walk-$t" "$img" 4096 > "$OUT/$t.txt" 2> "$OUT/$t.err" || { head -20 "$OUT/$t.err"; return 1; }
		echo "$t: $(wc -l < "$OUT/$t.txt") lines of output, $(grep -c 'runtime error' "$OUT/$t.err") UBSan reports"
		grep 'runtime error' "$OUT/$t.err" | sed 's/address 0x[0-9a-f]*/address/' | sort -u
	done
	cmp "$OUT/base.txt" "$OUT/fix.txt" && echo "same content" && ! grep -q 'runtime error' "$OUT/fix.err"
}
job image-960 image
exit $status
