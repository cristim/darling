#!/usr/bin/env bash
# Host tests of pending darling-libkqueue, darling-libdispatch and darling-foundation branches.
. "$(dirname "$0")/lib.sh"
need git gcc clang make python3 patch awk timeout
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-libkqueue
repo "$GITHUB_REPOSITORY_OWNER" darling-xnu
repo "$GITHUB_REPOSITORY_OWNER" darling-libdispatch
repo "$GITHUB_REPOSITORY_OWNER" darling-foundation
tree darling-libkqueue 19d865a846bb6ab57e33400e58a003cd20220881 kqueue
tree darling-libdispatch 621e98f1d745e1489d46b553254ea6541ba285c6 libdispatch
tree darling-foundation 78429ecbeac1ea7cc36d4fa631ef30af56487009 foundation
tree darling-xnu 16a230a340e3d31480b41d5cd5e881959ca83581 xnu
git -C "$work/xnu" update-ref refs/remotes/origin/main 16a230a340e3d31480b41d5cd5e881959ca83581 || exit 1
# the merge check fetches a pull request of the upstream repository
git -C "$work/repo/darling-libkqueue" remote set-url origin https://github.com/darlinghq/darling-libkqueue.git
git config --global user.name ci
git config --global user.email ci@invalid

# the Objective-C runtime which the two Foundation tests link: libobjc2 as Darling's cctools-port carries it
git init -q "$work/cctools" &&
	git -C "$work/cctools" fetch -q --depth 1 https://github.com/darlinghq/cctools-port.git 538a29944ca9140a32806fb7108aae1fe67b9f34 &&
	git -C "$work/cctools" checkout -q FETCH_HEAD || exit 1
{ (cd "$work/cctools/cctools" && CC=clang CXX=clang++ ./configure --target=powerpc-apple-darwin8 --disable-lto-support \
	--disable-xar-support --disable-tapi-support && make -j4 -C libobjc2); } > "$logs/libobjc2.log" 2>&1 ||
	{ tail -30 "$logs/libobjc2.log"; exit 1; }
mkdir -p "$work/objc2/lib" "$work/objc2/include"
cp "$work/cctools/cctools/libobjc2/.libs/libobjc.a" "$work/objc2/lib/" || exit 1
cp -r "$work/cctools/cctools/libobjc2/objc" "$work/objc2/include/" || exit 1

export KQUEUE=$work/kqueue XNU=$work/xnu LIBDISPATCH=$work/libdispatch FOUNDATION=$work/foundation OBJC2=$work/objc2

echo "open files limit: $(ulimit -n) (hard $(ulimit -Hn))"
# dup-close.sh writes its own log and has no verdict line; check.py applies the expected results to it
kqueue() {
	bash "$ci/libkqueue/dup-close.sh"
	cat "$OUT/step6.log"
	python3 -I "$ci/libkqueue/check.py" "$OUT/step6.log"
}
job kqueue kqueue
job base64 bash "$ci/libdispatch/run.sh"
job kvc bash "$ci/foundation/run.sh"
# For information: the kvc test includes <objc/encoding.h> ahead of the header which declares its types, so
# if it does not compile as it is, this shows what the rest of the script gives with that header first. The
# verdict above stands either way.
echo "===== kvc with <objc/runtime.h> first (information only)"
mkdir -p "$work/out/kvc-runtime-first"
OUT=$work/out/kvc-runtime-first CC="clang -include objc/runtime.h" bash "$ci/foundation/run.sh" 2>&1 | tee "$logs/kvc-runtime-first.log"
echo "kvc with runtime.h first: exit ${PIPESTATUS[0]}" | tee -a "$logs/results.log"
cp "$work"/out/base64/*.log "$work"/out/kvc/*.log "$logs/" 2> /dev/null
exit $status
