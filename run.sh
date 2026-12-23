#!/bin/bash
sw_vers
cd probes
clang -fno-objc-arc -framework AppKit launchresult.m -o ../launchresult 2>/dev/null || { echo NOT COMPILED; exit 1; }
cd .. && perl -e 'alarm 480; exec @ARGV' ./launchresult 2>/dev/null; echo "exit $?"
