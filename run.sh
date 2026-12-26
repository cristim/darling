#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall kinds.m -framework Foundation -o kinds || exit 1
for list in *.txt; do echo "=== ${list%.txt}"; perl -e 'alarm 60; exec @ARGV' ./kinds "${list%.txt}" || echo "exit $?"; done
