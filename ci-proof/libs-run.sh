#!/usr/bin/env bash
# Host tests of pending darling-libkqueue, darling-libdispatch and darling-foundation branches.
. "$(dirname "$0")/lib.sh"
need git gcc clang cmake ninja python3 patch awk timeout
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

# the GNUstep Objective-C runtime which the two Foundation tests link, as a static library
git clone -q --depth 1 --branch v2.2.1 --recurse-submodules https://github.com/gnustep/libobjc2.git "$work/libobjc2" || exit 1
echo "libobjc2 $(git -C "$work/libobjc2" rev-parse HEAD)"
{ cmake -S "$work/libobjc2" -B "$work/libobjc2/build" -G Ninja -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ \
	-DCMAKE_ASM_COMPILER=clang -DCMAKE_BUILD_TYPE=Release -DBUILD_STATIC_LIBOBJC=ON -DTESTS=OFF &&
	cmake --build "$work/libobjc2/build"; } > "$logs/libobjc2.log" 2>&1 || { tail -30 "$logs/libobjc2.log"; exit 1; }
mkdir -p "$work/objc2/lib" "$work/objc2/include"
cp "$work/libobjc2/build/libobjc.a" "$work/objc2/lib/" || exit 1
cp -r "$work/libobjc2/objc" "$work/objc2/include/" || exit 1

export KQUEUE=$work/kqueue XNU=$work/xnu LIBDISPATCH=$work/libdispatch FOUNDATION=$work/foundation OBJC2=$work/objc2

# dup-close.sh writes its own log and has no verdict line; check.py applies the expected results to it
kqueue() {
	bash "$ci/libkqueue/dup-close.sh"
	cat "$OUT/step6.log"
	python3 -I "$ci/libkqueue/check.py" "$OUT/step6.log"
}
job kqueue kqueue
job base64 bash "$ci/libdispatch/run.sh"
job kvc bash "$ci/foundation/run.sh"
cp "$work"/out/base64/*.log "$work"/out/kvc/*.log "$logs/" 2> /dev/null
exit $status
