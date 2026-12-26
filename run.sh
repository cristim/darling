#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -o probe || exit 1
for m in serialize-noblock serialize deserialize; do
    echo "== $m"
    perl -e 'alarm 10; exec @ARGV' ./probe $m 2>/dev/null </dev/null; rc=$?
    [ $rc = 0 ] || echo "RC $m $rc"
done
