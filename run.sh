#!/bin/bash
sw_vers
cd probes
swiftc uttype.swift -o ../uttype.bin 2>/dev/null || echo NOT COMPILED
../uttype.bin 2>/dev/null; echo "exit $?"
