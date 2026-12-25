#!/bin/bash
# cases.sh <binary>: every case in its own process
./$1 2>&1; for i in $(seq 0 17); do for m in 0 1 2 3 4 5; do ./$1 $i $m 2>/dev/null; r=$?; [ $r = 0 ] || echo "== $i mode $m CRASH $r"; done; done
