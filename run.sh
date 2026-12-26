#!/bin/bash
sw_vers
clang -Wall -Wno-deprecated-declarations probe.c -framework CoreGraphics -o probe || exit 1
./probe displays
for d in main 0 0x7ffffff0; do
  for q in $(seq -1 32); do ./probe ask "$d" "$q"; rc=$?; [ $rc = 0 ] || echo "display=$d query=$q rc=$rc"; done
done
exit 0
