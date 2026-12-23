#!/bin/bash
sw_vers; uname -m
clang -o attachunwaited probes/attachunwaited.c 2>errors.txt || { echo NOT COMPILED; grep -o 'attachunwaited.c:[0-9]*:[0-9]*: error' errors.txt; exit 1; }
sudo perl -e 'alarm 100; exec @ARGV' ./attachunwaited; echo "exit $?"
