#!/bin/bash
set -u; uname -m; fail=0;
# cc_config.h knows arm64 only by the name Apple compilers define
[ "$(uname -m)" = aarch64 ] && export CFLAGS=-D__arm64__=1
 E=ec_public_key_validation
git config --global url.https://github.com/darlinghq/ctest.insteadOf https://github.com/cristim/ctest
git clone -q https://github.com/cristim/darling-corecrypto.git c && cd c && git checkout -q 883d3500e48754c3564099e9a743018ec449b118 && git submodule update -q --init || exit 1
bt() { cmake -S . -B ../$1 -DENABLE_TESTS=ON -DCMAKE_C_COMPILER=clang > ../$1.cfg 2>&1 || { tail -30 ../$1.cfg; exit 1; }
  cmake --build ../$1 -j4 > ../$1.log 2>&1 || { grep -m20 -E 'error|undefined' ../$1.log; tail -5 ../$1.log; exit 1; }
  ctest --test-dir ../$1 --output-on-failure > ../$1.txt 2>&1; tail -60 ../$1.txt; }
echo '## merged tree'; bt new; grep -Eq "$E \.+ +Passed" ../new.txt || fail=1
echo '## master ccec.c, new test: must fail'; git checkout -q 62456b473f62b29973322edf4902dfceb133c5d1 -- src/ccec.c; bt old; grep -Eq "$E \.+.*(Failed|Exception)" ../old.txt || fail=1
echo '## failing tests: merged, then master ccec.c'; for x in new old; do echo "$x:"; grep -E '^ +[0-9]+ - ' ../$x.txt; done
echo "fail=$fail"; exit $fail
