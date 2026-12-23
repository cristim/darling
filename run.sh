#!/bin/bash
sw_vers
cd probes
for t in uttype cold cnew; do echo "##### $t"; swiftc $t.swift -o ../$t.bin 2>/dev/null || echo NOT COMPILED; ../$t.bin 2>/dev/null; echo "exit $?"; done
