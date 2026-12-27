#!/bin/bash
# Compiles one small program against the runner's public SDK and prints its own lines. Of a compiler error only the error
# lines are shown: notes can quote the SDK's declarations.
cd "$(dirname "$0")" || exit 1; sw_vers
if ! clang -fobjc-exceptions -framework Cocoa -framework PDFKit follow.m -o follow > cc.txt 2>&1; then
  echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.m:[0-9]+:[0-9]+: (fatal )?error:' cc.txt | head -8 | cut -c1-300; echo "ALL DONE bad=1"; exit 1; fi
./follow 2>/dev/null | cut -c1-300; echo "RC ${PIPESTATUS[0]}"
echo "ALL DONE bad=0"
