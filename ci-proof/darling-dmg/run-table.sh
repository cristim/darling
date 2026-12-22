#!/usr/bin/env bash
# darling#960: read the reported image completely with darling-dmg master under ASan/UBSan and compare with 7z.
s=${OUT:?}
h=$(cd "$(dirname "$0")/run-table" && pwd)
git=${DMG_GIT:?}
sha=a754d5dda0b0d2859fcfd43364434a669286014b
url='https://download.sublimetext.com/Sublime%20Text%20Build%203211.dmg'
size=16411592
img=$s/img/sublime.dmg
fail=0
result() { echo "RESULT $1: exit $2"; [ "$2" = 0 ] || fail=1; }
finish() { [ $fail = 0 ] && echo "VERDICT: PASS" || echo "VERDICT: FAIL"; exit $fail; }
export TMPDIR=$s/tmp ASAN_OPTIONS=detect_leaks=0 LC_ALL=C.UTF-8
mkdir -p "$TMPDIR" "$s/img"
echo "tested SHA $sha"

# The branch for #960 (fix/run-table-test); needs no image.
table_commit=da55937d76c7c59aad55aff515167bfed1d4d94d
branch=2f8e263c5ac75ed36c6350d3065ef94f461652bd
b=$(mktemp -d "$s/branch.XXXXXX") || exit 1
mkdir "$b/src"
echo "tested SHA $branch (first commit $table_commit)"
checkout() { rm -rf "$b/export"; mkdir "$b/export"; git --git-dir=$git archive "$1" | tar -x -C "$b/export"; rsync -rc "$b/export/" "$b/src/"; }
make_tests() { cmake --build "$b/build" -j4 > "$b/build.log" 2>&1 || { tail -30 "$b/build.log"; return 1; }; }
run_tests() { ctest --test-dir "$b/build" --no-tests=error --timeout 120 --output-on-failure "$@"; }
branch_checks() {
	checkout $table_commit
	cmake -S "$b/src" -B "$b/build" -DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_STANDARD=17 \
		"-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O1 -g1 -fsanitize=address,undefined" \
		"-DCMAKE_EXE_LINKER_FLAGS=-fsanitize=address,undefined" "-DCMAKE_SHARED_LINKER_FLAGS=-fsanitize=address,undefined" > "$b/configure.log" || return 1
	make_tests; result "branch: build first commit" $? ; run_tests -R DMGRunTable; result "branch: table test at first commit" $?
	checkout $branch
	make_tests; result "branch: build" $?
	run_tests; local rc=$?; result "branch: all tests under ASan/UBSan" $rc
	[ $rc = 0 ] || return 0 # mutations mean nothing while the unmutated tree fails
	python3 -I "$h/mutations.py" "$b/src" "$b/build" "$git"; result "branch: every mutation caught" $?
}
branch_checks || result "branch: configure" 1
rm -rf "$b"
if [ ! -f "$img" ]; then
	[ -z "$(ls -A "$s/img")" ] || { echo "$s/img is not empty"; fail=1; finish; }
	curl -sSfL --max-filesize 20000000 --max-time 600 -o "$img" "$url"
fi
[ "$(stat -c %s "$img" 2>/dev/null)" = $size ]; result download-size $?
[ "$(stat -c %s "$img" 2>/dev/null)" = $size ] || finish
pin=531c84e24983927c59dc0c5611f605776f917d1c516af80c69c09ea232d24e01
got=$(sha256sum < "$img" | cut -d' ' -f1)
echo "image SHA-256 $got"
[ "$got" = "$pin" ]; result image-sha256 $?
[ "$got" = "$pin" ] || finish
run=$(mktemp -d "$s/run.XXXXXX") || exit 1
mkdir "$run/src" "$run/x" "$run/b64"
git --git-dir=$git archive $sha | tar -x -C "$run/src"
san="-fsanitize=address,undefined"
{ cmake -S "$run/src" -B "$run/build" -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_STANDARD=17 \
	"-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O1 -g1 $san" "-DCMAKE_SHARED_LINKER_FLAGS=$san" > "$run/configure.log" &&
	cmake --build "$run/build" --target dmg -j4 > "$run/build.log" 2>&1 &&
	g++ -std=c++17 -O1 -g1 $san -I"$run/src/src" $(pkg-config --cflags libxml-2.0) "$h/walk.cpp" -o "$run/walk" \
		-L"$run/build" -ldmg -lcrypto "-Wl,-rpath,$run/build"; }
rc=$?
[ $rc = 0 ] || tail -30 "$run/build.log"
result build $rc
[ $rc = 0 ] || finish

for block in 1 511 4096 65536 1048576; do
	timeout 1800 "$run/walk" "$img" $block > "$run/walk-$block.txt" 2> "$run/walk-$block.err"; rc=$?
	head -40 "$run/walk-$block.err"
	result "walk block=$block" $rc
	cmp -s "$run/walk-1.txt" "$run/walk-$block.txt"; result "same content block=$block" $?
done
echo "UBSan lines: $(cat "$run"/walk-*.err | grep -c 'runtime error')"
grep -h 'runtime error' "$run"/walk-*.err | sort -u | head
# This runs master only. Its one known report is shown above and is not counted; any other one fails.
! grep -h 'runtime error' "$run"/walk-*.err | grep -qv 'src/HFSBTree.cpp:120:.*load of misaligned address'; result "ubsan, other than HFSBTree.cpp:120" $?

echo "== independent reader: $(7z | sed -n 2p)"
7z x -y -tdmg -o"$run/x/part" "$img" > "$run/7z-part.log"; result 7z-partitions $?
hfs=$(find "$run/x/part" -type f -name '*.hfs*' | head -1)
"$run/walk" "$img" raw > "$run/raw.txt"; result raw-read $?
cat "$run/raw.txt"
[ -n "$hfs" ] && [ "$(sha256sum < "$hfs" | cut -d' ' -f1)" = "$(cut -f1 "$run/raw.txt")" ]; result "raw partition equals 7z's" $?
7z x -y -thfs -o"$run/x/files" "$hfs" > "$run/7z-files.log" 2>&1; rc=$?
tail -8 "$run/7z-files.log"
echo "7z files: exit $rc (refused links are reported there)"
python3 -I "$h/compare.py" "$run/walk-4096.txt" "$run/x/files"; result "files equal 7z's" $?

echo "== the 2021 decoder (34d3a346) on this image's tables, with this host's OpenSSL (Darling used LibreSSL)"
if g++ -O1 -w "$h/old.cpp" -o "$run/old" -lcrypto; then
	python3 -I "$h/plist.py" "$img" "$run/b64" | while read -r file full; do
		echo "$(basename "$file"): decoded $("$run/old" "$file") of $full bytes"
	done
fi
rm -rf "$run/x" "$run/build" "$run/src"
finish
