#!/bin/bash
sw_vers; uname -m
clang -fno-objc-arc -framework AppKit -framework CoreServices probes/badurl.m -o badurl 2>errors.txt || { echo NOT COMPILED; grep -o "badurl.m:[0-9]*:[0-9]*: error" errors.txt; exit 1; }
perl -e 'alarm 480; exec @ARGV' ./badurl 2>/dev/null; echo "exit $?"
