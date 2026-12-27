#!/bin/bash
sw_vers
clang -fobjc-arc -framework Foundation -framework CoreData probe.m -o p 2> err.txt || { grep -E 'error:' err.txt | head; exit 0; }
./p > out.txt 2>/dev/null; echo "rc $?"; grep -E '^(PASS|FAIL)' out.txt | head -60 | sed 's/^/R /'
