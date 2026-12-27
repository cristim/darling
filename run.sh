#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w -include objc/runtime.h geo.m -framework Foundation -o geo || exit 1
perl -e 'alarm shift; exec @ARGV' 100 ./geo < /dev/null 2>/dev/null > out.txt; echo "== nav $?"; cat out.txt; exit 0
