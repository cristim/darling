#!/bin/bash
sw_vers
cd probes
clang -w exc.c -o ../exc.bin 2>/dev/null || echo NOT COMPILED
../exc.bin 2>&1; echo "exit $?"
