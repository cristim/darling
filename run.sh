#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -Wall telephonyutilities_names.m -framework Foundation -o names || exit 1
perl -e 'alarm 60; exec @ARGV' ./names
