#!/bin/sh
[ -n "${APPLE_BUMP_BASH:-}" ] || { APPLE_BUMP_BASH=1; export APPLE_BUMP_BASH; exec /bin/bash "$0" "$@"; }
# exit 0 pass, 1 fail, 77 skipped (not a pass)
set -u
ulimit -c 0
fail() { echo "RESULT FAIL $*"; exit 1; }
pass() { echo "RESULT PASS $*"; exit 0; }
skip() { echo "RESULT SKIP $*"; exit 77; }
need() { local f; for f; do [ -x "$f" ] || skip "no $f in the guest"; done; }
W=$(mktemp -d /tmp/applebump.XXXXXX) && cd "$W" || fail "no work directory"
need /bin/cp /usr/bin/install /bin/rm
mkdir -p s/d/e out1 && echo 1 > s/a && echo 2 > s/d/e/b && ln -s a s/l && ln -s ../nowhere s/dead && chmod 640 s/a && chmod 750 s/d
/bin/cp -a s c1 || fail "cp -a"
[ "$(cat c1/a c1/d/e/b | tr '\n' ' ')" = "1 2 " ] && [ "$(readlink c1/l)" = a ] && [ "$(readlink c1/dead)" = ../nowhere ] || fail "cp -a: wrong tree"
[ "$(stat -f %Lp c1/a) $(stat -f %Lp c1/d)" = "640 750" ] || fail "cp -a: modes"
dd if=/dev/zero of=sp bs=1 count=0 seek=1048576 2>/dev/null; printf tail >> sp; printf head | dd of=sp conv=notrunc 2>/dev/null
/bin/cp sp sp2 && cmp sp sp2 || fail "file with holes"
echo keep > victim; ln -s victim lnk; echo new > n; /usr/bin/install -m 755 n lnk || fail "install"
[ "$(cat victim)" = keep ] && [ ! -L lnk ] && [ "$(cat lnk)" = new ] && [ "$(stat -f %Lp lnk)" = 755 ] || fail "install over a symlink"
echo o > out1/keep; mkdir r && ln -s ../out1 r/link && /bin/rm -rf r || fail "rm -rf"
[ ! -e r ] && [ "$(cat out1/keep)" = o ] || fail "rm -rf followed a symlink"
pass "cp, install, rm"
