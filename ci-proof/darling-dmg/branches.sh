#!/usr/bin/env bash
# One job for the four branches; each has its own tree and build directory and its own result line.
d=${OUT:?}
h=$(cd "$(dirname "$0")" && pwd)
export TMPDIR=$d/tmp
mkdir -p "$TMPDIR"
std="-DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_STANDARD=17"
san="-fsanitize=address,undefined"

checkout() { # commit
	rm -rf "$o/export"; mkdir -p "$o/export" "$t"
	git -C "$w" archive "$1" | tar -x -C "$o/export"
	rsync -rc "$o/export/" "$t/"
}
old() { git -C "$w" show "$1:$2" > "$t/$2"; } # commit, path
build() { # name, [directory]
	local b=${2:-$o/build}
	if [ "$b" = "$o/asan" ]; then
		cmake -S "$t" -B "$b" $std "-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O1 -g1 $san" "-DCMAKE_EXE_LINKER_FLAGS=$san" "-DCMAKE_SHARED_LINKER_FLAGS=$san" > "$o/configure.log" || return 1
	else
		cmake -S "$t" -B "$b" $std "-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O2" > "$o/configure.log" || return 1
	fi
	cmake --build "$b" -j4 > "$o/build-$1.log" 2>&1 || { tail -30 "$o/build-$1.log"; return 1; }
}
tests() { ctest --test-dir "${1:-$o/build}" --timeout 120 --output-on-failure "${@:2}"; }
export ASAN_OPTIONS=detect_leaks=0 # memory errors first; ubsan-leaks.py runs again with leaks shown
sanitized() { # builds $o/asan; memory errors fail, UBSan and leak reports are compared with master's
	build asan "$o/asan" && tests "$o/asan" || return 1
	python3 -I "$h/ubsan-leaks.py" "$o/asan" "$t" "$d/base/reports.txt"
}
base() { # master under the same sanitizers
	setup base "${DMG_ZLIB:?}"
	checkout origin/HEAD && build asan "$o/asan" || return 1
	tests "$o/asan"
	python3 -I "$h/ubsan-leaks.py" "$o/asan" "$t" | tee "$o/reports.txt"
}
summary() { tests "$@" 2>&1 | grep -E 'tests passed|tests failed|Failed|Timeout|FAIL|ERROR' | tr '\n' ' '; }
setup() { # letter, worktree
	o=$d/$1; t=$o/tree; w=$2; head=$(git -C "$w" rev-parse HEAD)
	echo; echo "######## $1: $(git -C "$w" branch --show-current) $head"
}
must_fail() { if tests "$@"; then echo "UNEXPECTED PASS"; return 1; else echo "(failed, as it must)"; fi; }

A() {
	setup A "${DMG_FUSE:?}"
	local rc=0
	checkout "$head" && build after || return 1
	echo "== all tests"; tests || rc=1
	echo "== ASan and UBSan"; sanitized || return 1
	echo "== the new tests against master's sources"
	old origin/HEAD src/main-fuse.cpp; old origin/HEAD src/CachedReader.cpp; build before || return 1
	for name in FuseErrors CachedReader; do must_fail "$o/build" -R "$name" || rc=1; done
	return $rc
}
B() {
	setup B "${DMG_DC42:?}"
	local rc=0
	checkout "$head" && build after || return 1
	echo "== all tests"; tests || rc=1
	echo "== ASan and UBSan"; sanitized || return 1
	echo "== without the DiskImage.cpp change"
	old origin/HEAD src/DiskImage.cpp; { build before && must_fail "$o/build" -R DiskCopy42; } || rc=1
	old "$head" src/DiskImage.cpp
	echo "== mutations"; python3 -I "$h/mutations.py" "$t" "$o/build" "$h/mutate.py" || rc=1
	return $rc
}
D() {
	setup D "${DMG_ZLIB:?}"
	local rc=0 f files="HFSZlibReader HFSHighLevelVolume HFSAttributeBTree HFSFork SubReader"
	checkout "$head" && build after || return 1
	echo "== all tests"; tests || rc=1
	echo "== ASan and UBSan"; sanitized || return 1
	echo "== the new test against master's sources, under ASan"
	for f in $files; do old origin/HEAD "src/$f.cpp"; done
	{ build before "$o/asan" && must_fail "$o/asan" -R ClassicHFSReadPath; } || rc=1
	for f in $files; do old "$head" "src/$f.cpp"; done
	build restore "$o/asan" || return 1
	echo "== mutations, under ASan"; python3 -I "$h/hfs-mutations.py" "$t" "$o/asan" || rc=1
	return $rc
}
history() {
	setup C "${DMG_ISO:?}"
	echo "== every commit builds and passes its tests (ISO9660Test exists from 'Open ISO 9660 disk images' on)"
	local c rc=0
	for c in $(git -C "$w" rev-list --reverse origin/HEAD..HEAD); do
		checkout "$c"; build "$c" || { rc=1; continue; }
		echo "$(git -C "$w" log -1 --format='%h %s' "$c"): $(summary)"
		tests > /dev/null 2>&1 && continue
		rc=1
		# Information only, the result stays failed: the same commit with the later fix of the test images
		git -C "$w" diff f9d5310 c235434 -- test/test-iso9660.cpp > "$o/fixture.patch"
		(cd "$t" && patch -s -p1 < "$o/fixture.patch") && build "$c-fixture" && echo "  with the fixture fix: $(summary)"
	done
	return $rc
}
C() {
	setup C "${DMG_ISO:?}"
	local rc=0
	checkout "$head" && build after || return 1
	echo "== all tests"; tests || return 1
	echo "== ASan and UBSan, before anything is changed"; sanitized || return 1
	echo "== ISO tests without the DiskImage.cpp change"
	old b81ed63 src/DiskImage.cpp; { build iso-before && must_fail "$o/build" -R ISO9660; } || rc=1
	old "$head" src/DiskImage.cpp
	echo "== far UDIF locations with neither the bounds check nor the CachedReader fix"
	python3 -I "$h/mutate.py" "$t/src/ISO9660Volume.cpp" 'offset > length || uint64_t(count) > length - offset || ' ''
	old origin/HEAD src/CachedReader.cpp; { build far && must_fail "$o/build" -R ISO9660; } || rc=1
	old "$head" src/ISO9660Volume.cpp; old "$head" src/CachedReader.cpp
	echo "== FUSE, as this user: first with master's main-fuse.cpp, then with the fix"
	old origin/HEAD src/main-fuse.cpp
	{ build live-before && live 'bad: .*Input/output error' 'good: .*Input/output error'; } || rc=1
	old "$head" src/main-fuse.cpp
	{ build live-after && live 'bad: .*Operation not supported' 'good: Hello'; } || rc=1
	echo "== cross-check with images written by bsdtar (mkisofs and xorriso are not installed)"
	g++ -O2 -std=c++17 -I"$t/src" "$h/dump.cpp" -o "$o/dump" -L"$o/build" -ldmg "-Wl,-rpath,$o/build" || return 1
	# ISO 9660 without Rock Ridge allows 8 directory levels, so only the first image gets the deeper tree
	local s deep opts
	for deep in "$o/src/d1/d2/d3/d4/d5/d6/d7/d8/d9" "$o/src-shallow/d1/d2/d3/d4/d5/d6"; do
		s=${deep%%/d1/*}
		mkdir -p "$deep"
		echo deep > "$deep/bottom.txt"
		echo long > "$s/A rather long file name, with spaces.txt"
		echo run > "$s/tool"; chmod 755 "$s/tool"
		ln -sfn d1/d2 "$s/link"
	done
	for opts in "" '!rockridge' '!rockridge,!joliet'; do
		echo "-- options: $opts"
		s=$o/src; [ -z "$opts" ] || s=$o/src-shallow
		bsdtar --format=iso9660 ${opts:+--options "$opts"} -cf "$o/cross.iso" -C "$s" . && "$o/dump" "$o/cross.iso" || rc=1
	done
	echo "== mutations, under ASan"; build restore "$o/asan" && python3 -I "$h/iso-mutations.py" "$t" "$o/asan" || rc=1
	return $rc
}
live() { # expected line for the refused file, then for the other one
	local out
	out=$(bash "$h/fuse-live.sh" "$o/build/darling-dmg" "$o" 2>&1)
	echo "$out"
	grep -q "^$1" <<< "$out" && grep -q "^$2" <<< "$out" || { echo "UNEXPECTED FUSE RESULT, wanted: $1 / $2"; return 1; }
}
cxx20() { # the new test files with the compiler's default standard
	echo; echo "######## the new tests built as C++20 (this compiler's default)"
	o=$d/C; t=$o/tree; w=${DMG_ISO:?}
	checkout HEAD
	cmake -S "$t" -B "$o/cxx20" -DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= > "$o/configure.log" &&
	cmake --build "$o/cxx20" -j4 --target DiskCopy42Test ISO9660Test FuseErrorsTest CachedReaderTest > "$o/build-cxx20.log" 2>&1 &&
	tests "$o/cxx20" -R 'DiskCopy42|ISO9660|FuseErrors|CachedReader'
}
base; echo "RESULT base (master's own reports): exit $?"
for branch in A B D C C-history cxx20; do
	f=$branch; [ "$f" = C-history ] && f=history
	"$f"; rc=$?
	echo "RESULT $branch: exit $rc"
done
