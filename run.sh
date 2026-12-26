#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -Wall kinds.m -framework Foundation -o kinds || exit 1
perl -e 'alarm 60; exec @ARGV' ./kinds names.txt
