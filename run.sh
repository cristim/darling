#!/bin/bash
set -eu
sw_vers -productVersion
xcrun clang -fobjc-arc -Wall -Wno-deprecated-declarations -framework AppKit values.m -o values
./values
