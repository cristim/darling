#!/bin/bash
sw_vers; uname -m
clang -fno-objc-arc -framework Foundation probes/bundlelookup.m -o bundlelookup 2>errors.txt || { echo NOT COMPILED; grep -o "bundlelookup.m:[0-9]*:[0-9]*: error" errors.txt; exit 1; }
perl -e 'alarm 60; exec @ARGV' ./bundlelookup 2>/dev/null; echo "exit $?"
