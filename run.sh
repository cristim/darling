#!/bin/bash
sw_vers
clang -Wall -fobjc-arc probe.m -framework AppKit -o probe || exit 1
./probe; echo "rc=$?"
