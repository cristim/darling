#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework Foundation -o p || exit 1
{
for s in f0 fl fl0 flo fs fsl fl0o fol f0l fcl flc flll lf lfo lf0 dl dlo sf sfl sfo fsf lcf cfl clf flf fld 0fl f00l; do echo "W $s Helvetica en"; done
for s in s s0 sf fs sl ls so sfo sc ss dsl ds sd; do echo "L $s Helvetica en"; echo "L $s HiraginoSans-W3 ja"; done
} | xargs -P 6 -L 1 sh -c 'perl -e "alarm 10; exec @ARGV" ./p "$@" </dev/null 2>/dev/null || echo "RC $* $?"' _
echo done
