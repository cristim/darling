#!/bin/bash
sw_vers; uname -m
clang -fobjc-arc -framework Foundation -framework CoreText probes/unregfont.m -o unregfont 2>errors.txt || { echo NOT COMPILED; grep -o "unregfont.m:[0-9]*:[0-9]*: error" errors.txt; exit 1; }
perl -e 'alarm 180; exec @ARGV' ./unregfont 2>/dev/null; echo "exit $?"
