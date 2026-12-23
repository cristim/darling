#!/bin/bash
sw_vers
cd probes
clang -O1 -w wait.c -o ../wait.bin 2>/dev/null || echo NOT COMPILED
sudo ../wait.bin 2>&1; echo "exit $?"
