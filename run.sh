#!/bin/bash
sw_vers
clang -Wall -fno-objc-arc probe.m -framework Foundation -framework AppKit -o probe || exit 1
F=/System/Library/Frameworks
for l in "" /System/Library/PrivateFrameworks/DocumentCamera.framework/DocumentCamera $F/PencilKit.framework/PencilKit $F/PaperKit.framework/PaperKit; do
  echo "=== with: ${l##*/}"; ./probe $l; echo "status=$?"
done
echo "rc=0"
