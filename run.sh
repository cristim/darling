#!/bin/bash
cd "$(dirname "$0")" || exit 1; clang -Wall t.c -framework CoreGraphics -framework CoreFoundation -o t || exit 1; uname -m; echo "== apple"; perl -e 'alarm 25; exec @ARGV or exit 127' ./t
