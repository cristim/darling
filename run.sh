#!/bin/bash
sw_vers; uname -m
clang -o attach-no-handler probes/attach-no-handler.c 2>errors.txt || { echo NOT COMPILED; grep -o 'attach-no-handler.c:[0-9]*:[0-9]*: error' errors.txt; exit 1; }
sudo perl -e 'alarm 100; exec @ARGV' ./attach-no-handler; echo "exit $?"
