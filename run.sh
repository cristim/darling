#!/bin/bash
sw_vers
clang -fno-objc-arc probe.m -framework AppKit -framework Foundation -o probe || exit 1
./probe 2>&1; echo "probe rc=$?"
