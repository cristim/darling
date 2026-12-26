#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -framework AppKit -o probe || exit 1
F=/System/Library/Frameworks
for l in "" $F/PencilKit.framework/PencilKit $F/PaperKit.framework/PaperKit $F/QuickLookUI.framework/QuickLookUI $F/WebKit.framework/WebKit; do
  echo "=== with: ${l##*/}"; ./probe $l; echo "status=$?"
done
echo "rc=0"
