#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -framework CoreData -o probe || exit 1
./probe; echo "rc=$?"
