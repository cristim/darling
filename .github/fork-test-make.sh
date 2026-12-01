#!/bin/bash
# FORK TEST ONLY. Never to be upstreamed.
#
# Runs make in the build directory $1 with -k, so that one compile error does not hide the ones that
# are independent of it, and lists every distinct error at the end. A failed build leaves
# $1/.fork-test-failed with that list instead of failing here, so that the other build directory
# (indep and arch) is built too; debian/rules fails the package step when the file exists.
dir=$1
cd "$dir" || exit 1
log=$(mktemp)
make -k -j"$(nproc)" 2>&1 | tee "$log"
rc=${PIPESTATUS[0]}
if [ "$rc" -ne 0 ]; then
  {
    echo "===== FORK TEST: make -k in $dir exited $rc; distinct errors ====="
    grep -E ' error: |fatal error:|FAILED:|undefined reference|\*\*\* \[' "$log" | sort -u
    echo "===== FORK TEST: end of distinct errors ====="
  } | tee .fork-test-failed
fi
rm -f "$log"
exit 0
