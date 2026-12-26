#!/bin/bash
# Compiles each AppIntents test against the runner's public SDK and runs it. Prints the tests' own lines and, for a
# test that does not compile, only the error lines (no notes: those can quote the SDK's declarations).
cd "$(dirname "$0")" || exit 1; sw_vers; swiftc --version 2>&1 | head -1; mkdir -p out; bad=0
for t in tests/appintents_*.swift; do n=$(basename "$t" .swift); echo "== $n"
  if ! swiftc -swift-version 5 -target "$(uname -m)-apple-macosx26.0" -o "out/$n" "$t" 2> "out/$n.txt"; then
    echo "DOES NOT COMPILE"; grep -E '^[^ ]+\.swift:[0-9]+:[0-9]+: error:' "out/$n.txt" | sort -u | head -20; bad=1; continue; fi
  "out/$n" > "out/$n.out" 2>&1 & p=$!
  for _ in $(seq 60); do kill -0 $p 2>/dev/null || break; sleep 1; done
  if kill -0 $p 2>/dev/null; then kill -9 $p; echo "TIMED OUT"; fi
  wait $p; rc=$?; head -40 "out/$n.out" | cut -c1-300; echo "RC $n $rc"; [ $rc = 0 ] || bad=1
done
echo "ALL DONE bad=$bad"
