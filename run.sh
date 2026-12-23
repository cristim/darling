#!/bin/bash
# Builds and runs small programs that call documented macOS API. Prints only what they print; compiler messages are dropped.
sw_vers; uname -m; sdk=$(xcrun --show-sdk-path); mkdir -p out
echo "@@ constants"; clang -w constants.c -framework CoreFoundation -o out/constants 2>/dev/null && out/constants < constants.txt
[ -f bulk.c ] && { echo "@@ constants bulk"; clang -w bulk.c -framework CoreFoundation -o out/bulk 2>/dev/null && out/bulk < bulk.txt; echo "@@ constants bulk rc=$?"; }
for f in t/*; do
  n=$(basename "$f"); flags=(-w); case $f in *.m) flags+=(-fno-objc-arc);; esac; case $n in *cryptotokenkit*|*lacontext*|*localauth*) flags+=(-DCONTRACT_ONLY);; esac
  for w in $( { grep -hoE '^#(import|include) <[A-Za-z]+/' "$f" | sed 's/.*<//;s,/,,'; grep -h '^// CFLAGS:' "$f" | grep -oE -- '-framework [A-Za-z]+' | sed 's/.* //'; echo Foundation; } | sort -u); do [ -d "$sdk/System/Library/Frameworks/$w.framework" ] && flags+=(-framework "$w"); done
  if ! clang "$f" "${flags[@]}" -o "out/$n.bin" >/dev/null 2>&1; then echo "@@ $n NOT-COMPILED"; continue; fi
  perl -e 'alarm 60; exec @ARGV' "out/$n.bin" > "out/$n.txt" 2>&1 < /dev/null; echo "@@ $n rc=$?"; tail -c 30000 "out/$n.txt"; echo
done
# Last, because it may show a dialog and not return.
p=probe-EA-eventaccess.c; [ -x "out/$p.bin" ] && { perl -e 'alarm 60; exec @ARGV' "out/$p.bin" request > "out/$p.request.txt" 2>&1 < /dev/null; echo "@@ $p request rc=$?"; cat "out/$p.request.txt"; }
exit 0
