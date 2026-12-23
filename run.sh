#!/bin/bash
sw_vers
clang -arch arm64 -o /dev/null probes/ew.c 2>/dev/null; echo "arm64 compile: $?"
clang -arch x86_64 -o ew probes/ew.c 2>/dev/null; echo "x86_64 compile: $?"
./ew; echo "exit $?"
