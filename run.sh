#!/bin/bash
# Compiles one small program against the runner's public SDK and prints its own lines. Of a compiler error only the error
# lines are shown: notes can quote the SDK's declarations.
cd "$(dirname "$0")" || exit 1; sw_vers
if ! clang -fobjc-exceptions -framework Foundation -framework Quartz opener.m -o opener > cc.txt 2>&1; then
  echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.m:[0-9]+:[0-9]+: (fatal )?error:' cc.txt | head -8 | cut -c1-300; echo "ALL DONE bad=1"; exit 1; fi
for p in sequence end twice; do echo "== $p"; ./opener $p 2>/dev/null | cut -c1-800; echo "RC $p ${PIPESTATUS[0]}"; done
echo "ALL DONE bad=0"
