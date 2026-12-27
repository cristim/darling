#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fno-objc-arc -w consts.m -framework Foundation -o consts && echo "== consts" && perl -e 'alarm shift; exec @ARGV' 20 ./consts; exit 0
