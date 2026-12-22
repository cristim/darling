#!/usr/bin/env bash
# darling-dmg: the HFS+ B-tree. STAGE=first is fix/btree-node-size on master, STAGE=second is
# fix/btree-cycles-and-lengths on top of it.
[ "${STAGE:-}" != attr-name ] || exec bash "$(dirname "$0")/attr-name.sh"
. "$(dirname "$0")/../lib.sh"
need git g++ cmake ctest python3 pkg-config curl
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-dmg
case ${STAGE:?} in
	first) base=585da3036bbb46dabcfe3cd06971461440b5561a fix=7438131886ee14fea3fd6e31c9d13a5ccdb066ff ;;
	second) base=7438131886ee14fea3fd6e31c9d13a5ccdb066ff fix=e3d0688a37c042d95dfde462f69b54c5582cfd50 ;;
	*) echo "unknown STAGE $STAGE"; exit 1 ;;
esac
tree darling-dmg $base base
tree darling-dmg $fix fix
tree darling-dmg $base before
git -C "$work/before" checkout -q $fix -- CMakeLists.txt test/hfs-btree-image.h test/test-hfs-btree-bounds.cpp || exit 1
# the second change gives getRecordData a size: the code before it takes none
grep -q 'getRecordData(uint16_t recordIndex) const' "$work/before/src/HFSBTreeNode.h" &&
	sed -i 's/getRecordData<char>(i, 1)/getRecordData<char>(i)/' "$work/before/test/test-hfs-btree-bounds.cpp"
export UBSAN_OPTIONS=print_stacktrace=0 ASAN_OPTIONS=detect_leaks=0
san="-fsanitize=address,undefined -fno-sanitize-recover=all"

# configure <source> <build> <plain|asan>
configure() {
	local flags=()
	[ "$3" = asan ] && flags=("-DCMAKE_CXX_FLAGS=$san" "-DCMAKE_EXE_LINKER_FLAGS=$san" "-DCMAKE_SHARED_LINKER_FLAGS=$san")
	cmake -S "$1" -B "$2" -DWITH_DMG_TESTS=ON -DAPFS_FUSE_SOURCE_DIR= -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_STANDARD=17 "${flags[@]}" > "$2.configure.log" 2>&1 ||
		{ cat "$2.configure.log"; return 1; }
}
compile() { cmake --build "$1" -j4 "${@:2}" > "$1.build.log" 2>&1 || { grep -m20 -B3 'error' "$1.build.log"; return 1; }; }

# old: the base already gets these right. new: it gets them wrong with any build. sanitizer: it
# reads past a node, which only the sanitizer is sure to see. either: reported only.
sound="node-size-512 node-size-4096 node-size-32768 sound-records catalog-sound attribute-sound extent-sound attribute-other-file extent-other-file extent-other-file-index"
unsound="node-size-0 node-size-8 node-size-256 node-size-1000 node-size-1023 node-size-1536 node-size-49152 record-count empty-index-node record-offset record-offset-at-end key-length child-number far-node child-past-tree catalog-name attribute-name attribute-name-lookup attribute-index-name"
keys="catalog-key-at-end extent-key-at-end attribute-key-length attribute-key-at-end"
others="catalog-other-parent-name catalog-other-parent-list"
if [ $STAGE = first ]; then
	old=$sound new=$unsound sanitizer=$keys either=$others
else
	old="$sound $unsound $keys $others tree-depth-low tree-depth-high" either=""
	new="index-cycle catalog-record-type catalog-folder-cut catalog-file-cut extent-record-cut"
	sanitizer="catalog-folder-at-end"
fi

# cases <source> <plain|asan> <before|after>: every case on its own, with what it reports
cases() {
	configure "$work/$1" "$OUT/b" "$2" && compile "$OUT/b" --target HFSBTreeBoundsTest || return 1
	local c rc want bad=0
	for c in $old $new $sanitizer $either; do
		timeout 60 "$OUT/b/HFSBTreeBoundsTest" $c > "$OUT/$c.log" 2>&1
		rc=$?
		echo "case $c: exit $rc: $(grep -m1 -E '^(ok|FAIL)|ERROR: AddressSanitizer|runtime error|terminate called' "$OUT/$c.log" | sed 's/0x[0-9a-f]*/X/g;s/==[0-9]*==//;s|/home/runner/work/_temp/work/||' | cut -c1-200)"
		want=0
		if [ "$3" = before ]; then
			case " $either " in *" $c "*) want=any;; esac
			case " $new " in *" $c "*) want=fail;; esac
			case " $sanitizer " in *" $c "*) if [ "$2" = asan ]; then want=fail; else want=any; fi;; esac
		fi
		case $want in
			0) [ $rc = 0 ] || bad=1;;
			fail) [ $rc != 0 ] || bad=1;;
		esac
	done
	return $bad
}
# all tests, the new one included
all_tests() { configure "$work/$1" "$OUT/b" "$2" && compile "$OUT/b" && ctest --test-dir "$OUT/b" --no-tests=error --timeout 300 --output-on-failure; }

# the instructions of every object in a build
code() { (cd "$1" && find . -name '*.o' | sort | xargs objdump -d --no-show-raw-insn | grep -v 'file format' | sha256sum); }

# mutate <file> <old> <new>: build the fixed tree, undo one change, rebuild in the same place,
# require other instructions and a failing test, restore
mutate() {
	local rc=1 clean mutated
	configure "$work/fix" "$OUT/b" asan && compile "$OUT/b" --target HFSBTreeBoundsTest || return 1
	clean=$(code "$OUT/b")
	python3 -I -c 'import sys; p, old, new = sys.argv[1:]; s = open(p).read(); assert s.count(old) == 1, old; open(p, "w").write(s.replace(old, new))' "$work/fix/$1" "$2" "$3" || return 1
	if compile "$OUT/b" --target HFSBTreeBoundsTest; then
		mutated=$(code "$OUT/b")
		if [ "$clean" != "$mutated" ]; then
			echo "compiled code changed"
			timeout 120 "$OUT/b/HFSBTreeBoundsTest" > "$OUT/test.log" 2>&1
			rc=$?
			grep -E '^FAIL|ERROR: AddressSanitizer|runtime error|terminate called' "$OUT/test.log" | head -4
			echo "mutated test: exit $rc"
			[ $rc != 0 ]; rc=$?
		else
			echo "compiled code unchanged"
		fi
	fi
	git -C "$work/fix" checkout -q -- "$1" || return 1
	return $rc
}

job before-asan-cases cases before asan before
job before-plain-cases cases before plain before
job after-asan-cases cases fix asan after
job after-asan-all-tests all_tests fix asan
job after-plain-all-tests all_tests fix plain
node=src/HFSBTreeNode.h tree=src/HFSBTree.cpp
catalog=src/HFSCatalogBTree.cpp attribute=src/HFSAttributeBTree.cpp extent=src/HFSExtentsOverflowBTree.cpp
if [ $STAGE = first ]; then
	job mutation-size-minimum mutate $tree 'nodeSize < 512 || ' ''
	job mutation-size-power-of-two mutate $tree ' || (nodeSize & (nodeSize - 1))' ''
	job mutation-offset-64bit mutate $node 'uint64_t(nodeSize)*nodeIndex);' 'nodeSize*nodeIndex);'
	job mutation-record-index mutate $node 'if (recordIndex >= recordCount())' 'if (false)'
	job mutation-wildcard-fixed-key mutate $node 'm_fixedKeys ? m_node->getFixedKey<KeyType>(m_index) : ' ''
	job mutation-offset-table mutate $node 'checkInNode((recordIndex + 1) * sizeof(uint16_t));' ''
	job mutation-fixed-key mutate $node 'checkInNode(recordOffset + 14);' ''
	job mutation-key-length mutate $node 'checkInNode(recordOffset + sizeof(uint16_t) + be(keyLength));' ''
	job mutation-child-number mutate $node 'checkInNode(data - descPtr() + sizeof(child));' ''
	job mutation-short-read mutate $node 'throw io_error("Short read of BTree node. "' 'throw std::runtime_error("Short read of BTree node. "'
	job mutation-catalog-name mutate $catalog 'checkName(recordKey);' ''
	job mutation-attribute-name mutate $attribute 'throw io_error("Attribute name longer than its key");' ';'
	job mutation-catalog-parent-first mutate $catalog 'recordKey = leafNodePtr->getFixedKey<HFSPlusCatalogKey>(i);' 'recordKey = leafNodePtr->getRecordKey<HFSPlusCatalogKey>(i);'
	job mutation-volume-name-parent-first mutate $catalog 'leafPtr->getFixedKey<HFSPlusCatalogKey>(i)' 'leafPtr->getRecordKey<HFSPlusCatalogKey>(i)'
	job mutation-attribute-list-file-first mutate $attribute 'leaf.getFixedKey<HFSPlusAttributeKey>(i)' 'leaf.getRecordKey<HFSPlusAttributeKey>(i)'
	job mutation-attribute-lookup-file-first mutate $attribute 'leafNode.getFixedKey<HFSPlusAttributeKey>(i)' 'leafNode.getRecordKey<HFSPlusAttributeKey>(i)'
	job mutation-extent-file-first mutate $extent 'leaf.getFixedKey<HFSPlusExtentKey>(i)' 'leaf.getRecordKey<HFSPlusExtentKey>(i)'
else
	job mutation-data-size mutate $node 'checkInNode(data - descPtr() + size);' 'checkInNode(data - descPtr());'
	job mutation-child-number mutate $node 'getRecordData<char>(recordIndex, sizeof(child))' 'getRecordData<char>(recordIndex, 0)'
	job mutation-header-depth mutate $tree 'comp, wildcard, 32);' 'comp, wildcard, be(m_header.treeDepth));'
	job mutation-descent mutate $tree 'if (levels < 2)' 'if (false)'
	job mutation-catalog-record-type mutate $catalog '(i, sizeof(RecordType))' '(i, 0)'
	job mutation-catalog-folder-size mutate $catalog '? sizeof(HFSPlusCatalogFolder)' '? sizeof(HFSPlusCatalogFile)'
	job mutation-extent-size mutate $extent '(i, 8 * sizeof(HFSPlusExtentDescriptor))' '(i, 0)'
fi

# The darling#960 image: read every file before and after.
image() {
	local url='https://download.sublimetext.com/Sublime%20Text%20Build%203211.dmg' img=$OUT/sublime.dmg t
	local pin=531c84e24983927c59dc0c5611f605776f917d1c516af80c69c09ea232d24e01
	curl -sSfL --max-filesize 20000000 --max-time 600 -o "$img" "$url" || return 1
	echo "$pin  $img" | sha256sum -c - || return 1
	for t in base fix; do
		configure "$work/$t" "$OUT/$t" plain || return 1
		# the reports of the two trees are wanted in full, so do not stop at the first one
		cmake "$OUT/$t" "-DCMAKE_CXX_FLAGS=-fsanitize=address,undefined" "-DCMAKE_SHARED_LINKER_FLAGS=-fsanitize=address,undefined" > /dev/null && compile "$OUT/$t" --target dmg || return 1
		g++ -std=c++17 -O1 -g1 -fsanitize=address,undefined -I"$work/$t/src" $(pkg-config --cflags libxml-2.0) "$ci/darling-dmg/run-table/walk.cpp" \
			-o "$OUT/walk-$t" -L"$OUT/$t" -ldmg -lcrypto "-Wl,-rpath,$OUT/$t" || return 1
		"$OUT/walk-$t" "$img" 4096 > "$OUT/$t.txt" 2> "$OUT/$t.err" || { head -20 "$OUT/$t.err"; return 1; }
		echo "$t: $(wc -l < "$OUT/$t.txt") lines of output, $(grep -c 'runtime error' "$OUT/$t.err") UBSan reports"
		grep 'runtime error' "$OUT/$t.err" | sed 's/address 0x[0-9a-f]*/address/' | sort -u
	done
	cmp "$OUT/base.txt" "$OUT/fix.txt" && echo "same content" && ! grep -q 'runtime error' "$OUT/fix.err"
}
job image-960 image
exit $status
