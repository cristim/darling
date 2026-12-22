#!/usr/bin/env bash
# Host tests of the darling-foundation KVC struct size branch.
. "$(dirname "$0")/lib.sh"
need git clang make python3 awk timeout
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-foundation
tree darling-foundation ee78105b68c9b21db5bc8f08643e7c2e8553c762 foundation

# the Objective-C runtime which the two tests link: libobjc2 as Darling's cctools-port carries it
git init -q "$work/cctools" &&
	git -C "$work/cctools" fetch -q --depth 1 https://github.com/darlinghq/cctools-port.git 538a29944ca9140a32806fb7108aae1fe67b9f34 &&
	git -C "$work/cctools" checkout -q FETCH_HEAD || exit 1
{ (cd "$work/cctools/cctools" && CC=clang CXX=clang++ ./configure --target=powerpc-apple-darwin8 --disable-lto-support \
	--disable-xar-support --disable-tapi-support && make -j4 -C libobjc2); } > "$logs/libobjc2.log" 2>&1 ||
	{ tail -30 "$logs/libobjc2.log"; exit 1; }
mkdir -p "$work/objc2/lib" "$work/objc2/include"
cp "$work/cctools/cctools/libobjc2/.libs/libobjc.a" "$work/objc2/lib/" || exit 1
cp -r "$work/cctools/cctools/libobjc2/objc" "$work/objc2/include/" || exit 1

export FOUNDATION=$work/foundation OBJC2=$work/objc2
job kvc bash "$ci/foundation/run.sh"
cp "$work"/out/kvc/*.log "$logs/" 2> /dev/null
exit $status
