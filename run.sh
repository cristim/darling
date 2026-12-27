#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; run() { perl -e 'alarm 20; exec @ARGV or exit 127' "$1" 2>/dev/null; }
clang -fno-objc-arc -w addressbookcore_names.m -framework Foundation -o t || exit 1
clang -w -dynamiclib AddressBookCore.c -Wl,-reexport_framework,AddressBook -o own.dylib && clang -fno-objc-arc -w -DCORE="\"$PWD/own.dylib\"" addressbookcore_names.m -framework Foundation -o t_own || exit 1
clang -w -dynamiclib AddressBookCore.c -Wl,-needed_framework,AddressBook -o linked.dylib && clang -fno-objc-arc -w -DCORE="\"$PWD/linked.dylib\"" addressbookcore_names.m -framework Foundation -o t_linked || exit 1
echo "== apple"; run ./t || bad=1
echo "== own"; run ./t_own || bad=1
echo "== control: linked, not re-exported, must fail"; echo "AddressBook linked: $(otool -L linked.dylib | grep -c AddressBook.framework)"; run ./t_linked && bad=1
echo "== end"; exit $bad
