#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -w p.m -framework Foundation -o p || exit 1
echo "== p"; perl -e "alarm 60; exec @ARGV" ./p; echo "== end"
