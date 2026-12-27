#!/bin/bash
sw_vers -productVersion
clang -fno-objc-arc -framework Foundation -o t probe.m > build.txt 2>&1 || { echo "DOES NOT COMPILE"; grep -c error: build.txt; exit 0; }
./t > out.txt 2>&1; echo "RC $?"
grep -E '^(PASS|FAIL)' out.txt | head -20 | cut -c1-200
echo "other output lines: $(grep -vcE '^(PASS|FAIL)' out.txt)"
