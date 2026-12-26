#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -framework CoreFoundation -o probe || exit 1
./probe; echo "rc=$?"
