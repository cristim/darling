#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; clang -fno-objc-arc -w addressbookcore_names.m -framework Foundation -o t || exit 1
clang -w -dynamiclib AddressBookCore.c -Wl,-reexport_framework,AddressBook -o own.dylib && clang -fno-objc-arc -w -DCORE="\"$PWD/own.dylib\"" addressbookcore_names.m -framework Foundation -o t_own || exit 1
echo "== apple"; perl -e 'alarm 20; exec @ARGV or exit 127' ./t 2>/dev/null || bad=1
echo "== own"; perl -e 'alarm 20; exec @ARGV or exit 127' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
