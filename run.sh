#!/bin/bash
sw_vers; uname -m
cd probes
clang -fno-objc-arc -framework AppKit -framework CoreServices badlaunch.m -o ../badlaunch 2>../errors.txt || { echo NOT COMPILED; grep -o 'badlaunch.m:[0-9]*:[0-9]*: error' ../errors.txt; exit 1; }
cd .. && perl -e 'alarm 480; exec @ARGV' ./badlaunch 2>/dev/null; echo "exit $?"
