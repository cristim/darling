#!/bin/bash
# Compiles two small programs against the runner's public SDK, runs them and prints their own lines. Of a compiler error
# only the error lines are shown: notes can quote the SDK's declarations.
cd "$(dirname "$0")" || exit 1; sw_vers; clang --version | head -1; bad=0
for n in accessories test; do echo "== $n"
  if ! clang -fobjc-arc -fobjc-exceptions -mmacosx-version-min=26.0 -framework AppKit "$n.m" -o "$n" > "$n.txt" 2>&1; then
    echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.m:[0-9]+:[0-9]+: (fatal )?error:' "$n.txt" | sort -u | head -8 | cut -c1-300; bad=1; continue; fi
  "./$n" > "$n.out" 2>&1 & p=$!; s=0
  while kill -0 $p 2>/dev/null; do [ $s -lt 40 ] || { kill -9 $p; echo "TIMED OUT"; break; }; sleep 1; s=$((s + 1)); done
  wait $p 2>/dev/null; rc=$?
  # the programs' own lines only, no system log lines
  grep -E '^(height|order|item view|parentViewController|a list|needs|FAIL|PASS)' "$n.out" | head -40 | cut -c1-300; echo "RC $n $rc"; [ $rc = 0 ] || bad=1
done; echo "ALL DONE bad=$bad"
