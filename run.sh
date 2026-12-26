#!/bin/bash
ulimit -c 0
sw_vers
clang -Wall -fobjc-arc probe.m -framework CoreText -framework CoreGraphics -framework Foundation -o p || exit 1
./p kXTFontPropertyEnabled kXTFontPropertyFamilyName
{
T=$PWD/Test.ttf
for x in f d g u s p; do
  for s in XTGetScopeForFont; do for w in 0 1 2 3; do echo "$s $x $T $w"; done; echo "$s $x Helvetica 0"; echo "$s ${x}o Helvetica 0"; done
  for a in $x ${x}k ${x}K ${x}o ${x}ko ${x}0o; do echo "XTCopyPropertiesForFont $a Helvetica 0"; echo "XTCopyPropertiesForFont $a $T 1"; done
  for a in $x ${x}o; do echo "FPFontGetProtectionInfo $a Helvetica 0"; echo "FPFontGetProtectionInfo $a $T 0"; done
done
} | xargs -P 1 -L 1 sh -c 'perl -e "alarm 5; exec @ARGV" ./p "$@" </dev/null 2>/dev/null || echo "RC $* $?"' _ | sed "s#$PWD/##g"
echo done
