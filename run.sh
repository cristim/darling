#!/bin/bash
sw_vers
clang -fno-objc-arc probe.m -framework AppKit -framework Foundation -o probe || exit 1
./probe; echo "probe rc=$?"
