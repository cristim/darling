#!/bin/bash
set -u; uname -m
git clone -q --filter=blob:none https://github.com/cristim/darling-cocotron.git c && cd c && git checkout -q b42d2a9e58500bca4902ec3c9882c3e1b9ac7217 || exit 1
t=tests/coretext-manager-unregister-fonts-for-url-host.sh; fail=0
echo '## with the change'; sh $t 2>&1 | tail -5; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
echo '## old function, new test'; git checkout -q f6d0e70373eb23ae7358f7306db09158bcc377b2 -- CoreText/CTFontManager.m; if sh $t > o.txt 2>&1; then echo PASSES; fail=1; fi; tail -5 o.txt
exit $fail
