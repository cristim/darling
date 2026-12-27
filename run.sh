#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang p.m -framework Foundation -o p || exit 1
echo "== p"; ./p; s=$?; echo "== end"; exit $s
