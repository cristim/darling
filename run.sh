#!/bin/bash
sw_vers
clang -fobjc-arc -w -framework Foundation -framework CoreData -o t probe.m 2> cc.txt || { grep -E '^probe\.m:[0-9:]+ error' cc.txt | head -20; exit 1; }
./t 2>/dev/null > out.txt; echo "rc $?"; grep -E "^(PASS|FAIL)" out.txt | head -40 | cut -c1-200
