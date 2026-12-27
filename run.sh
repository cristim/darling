#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -Wall -Werror v.c -o v || exit 1
echo "== v"; ./v || exit 1; echo "== end"
