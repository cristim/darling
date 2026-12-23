#!/bin/bash
sw_vers
cd probes
swiftc uttype2.swift -o ../uttype.bin 2>/dev/null || echo NOT COMPILED
../uttype.bin 2>/dev/null; echo "exit $?"
