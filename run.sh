#!/bin/bash
cd "$(dirname "$0")" || exit 1; clang -w s.c -framework ApplicationServices -o s || exit 1; echo "== i"; perl -e 'alarm 25; exec @ARGV or exit 127' ./s 2>/dev/null; echo "status $?"; echo "== end"
