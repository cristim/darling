#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -o probe || exit 1
for m in "serialize-noblock both" "serialize save" "serialize delete" "serialize start" "deserialize junk" "deserialize delete"; do
    echo "== $m"
    perl -e 'alarm 10; exec @ARGV' ./probe $m 2>&1 </dev/null | grep -v '^objc\[' | grep -E '^(STAGE|CRASH|SERIALIZE|DESERIALIZE|EXCEPTION|ARRAY|RECORD|RECORDID|DATA|ARG)'
    rc=${PIPESTATUS[0]}
    [ $rc = 0 ] || echo "RC $m $rc"
done
