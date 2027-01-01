#!/bin/bash
# Runtime messages are dropped: only our own lines reach the log.
for p in clock relative timer ranges intervals; do
    [ -x "$p" ] || continue
    echo "## case $p"
    rc=0
    perl -e 'alarm shift; exec @ARGV' 240 "./$p" 2> /dev/null || rc=$?
    echo "case $p rc=$rc"
done
