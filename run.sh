#!/bin/bash
sw_vers
clang -fobjc-arc -w -framework Foundation -framework CoreData -o probe probe.m 2> cc.txt || { grep -E '^probe\.m:[0-9:]+ error' cc.txt | head -20; exit 1; }
./probe 2>/dev/null > out.txt; echo "rc $?"; grep '^P ' out.txt
