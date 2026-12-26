#!/bin/bash
sw_vers
clang -fobjc-arc -Wall -Wno-format-security -Wno-format-nonliteral probe.m -framework Cocoa -framework PDFKit -framework CoreGraphics -o probe || exit 1
r() { echo "== $*"; ./probe "$@" & p=$!; for _ in $(seq 100); do kill -0 $p 2>/dev/null || break; sleep 0.1; done; kill -9 $p 2>/dev/null; wait $p; rc=$?; [ $rc = 0 ] || echo "RC $* $rc"; }
r encodings
r wait 0; r wait 0.5; r wait 2
r controller plain; r controller enable; r controller enable-wait
for m in documentView PDFLayout akController bookmarkedPages documentMargins autoScaleFactorForPageWithSize:; do r $m none; r $m document; done
exit 0
