#!/bin/bash
sw_vers
clang -fobjc-arc -Wall -Wno-format-security -Wno-format-nonliteral probe.m -framework Cocoa -framework PDFKit -framework CoreGraphics -o probe || exit 1
r() {
  [ $SECONDS -lt 480 ] || { echo "out of time: $*"; return; }
  echo "== $*"; ./probe "$@" 2>err & p=$!
  for _ in $(seq 80); do kill -0 $p 2>/dev/null || break; sleep 0.1; done
  kill -9 $p 2>/dev/null; wait $p 2>/dev/null; rc=$?; [ $rc = 0 ] || { echo "RC $* $rc"; tail -5 err; }
}
r encodings; r model; r page
# Preview asks for type 12, style 0 (Highlight) first
r button 12 0
for t in $(seq 0 40); do r button $t 0; done
for s in 1 2 3; do for t in $(seq 0 12); do r button $t $s; done; done
exit 0
