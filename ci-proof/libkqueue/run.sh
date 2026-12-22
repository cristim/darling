#!/usr/bin/env bash
# Host tests of the pending darling-libkqueue branch.
. "$(dirname "$0")/../lib.sh"
need git gcc python3 patch awk timeout
versions
repo "$GITHUB_REPOSITORY_OWNER" darling-libkqueue
repo "$GITHUB_REPOSITORY_OWNER" darling-xnu
tree darling-libkqueue 67a9f7f6946ac1769d9667478ea7947f8fbe9bec kqueue
tree darling-xnu 16a230a340e3d31480b41d5cd5e881959ca83581 xnu
git -C "$work/xnu" update-ref refs/remotes/origin/main 16a230a340e3d31480b41d5cd5e881959ca83581 || exit 1
# the merge check fetches a pull request of the upstream repository
git -C "$work/repo/darling-libkqueue" remote set-url origin https://github.com/darlinghq/darling-libkqueue.git
git config --global user.name ci
git config --global user.email ci@invalid
export KQUEUE=$work/kqueue XNU=$work/xnu

echo "open files limit: $(ulimit -n) (hard $(ulimit -Hn))"
# dup-close.sh writes its own log and has no verdict line; check.py applies the expected results to it
kqueue() {
	bash "$ci/libkqueue/dup-close.sh"
	cat "$OUT/step6.log"
	python3 -I "$ci/libkqueue/check.py" "$OUT/step6.log"
}
job kqueue kqueue
exit $status
