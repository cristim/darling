#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0
for t in ids_addresses private_stub_names; do clang -w $t.m -framework Foundation -o $t || bad=1; echo "== $t"; perl -e 'alarm 60; exec @ARGV' ./$t || bad=1; done
defaults write -g AppleLocale de_DE; echo "== ids_addresses, home country de"; perl -e 'alarm 60; exec @ARGV' ./ids_addresses || bad=1
exit $bad
