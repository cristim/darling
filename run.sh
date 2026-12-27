#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0
for t in newscore parents; do clang -w $t.m -framework Foundation -o $t || bad=1; echo "== $t"; perl -e 'alarm 60; exec @ARGV' ./$t || bad=1; done
exit $bad
