#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
bad=0; T=private_stub_small2.m; S=$(xcrun --show-sdk-path); mac="-fno-objc-arc -w"; ios="$mac -target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks"
mf="-framework AppKit"; if="-framework Foundation -framework CoreGraphics"
clang $mac $T $mf -o t_mac & clang $ios $T $if -o t_ios & clang $ios m.m $if -o m & clang $mac -DDARLING -DONE_KIND -DROOT="\"$PWD/own\"" $T $mf -o o_mac & clang $ios -DDARLING -DONE_KIND -DROOT="\"$PWD/own\"" $T d.c $if -o o_ios & wait
while read -r n k p; do mkdir -p own/$p/$n.framework; f=$mac; l=$mf; [ $k = mac ] || { f=$ios; l="$if -framework UIKit"; }; clang $f -I. -fvisibility=hidden -dynamiclib src/$n.m $l -install_name "$PWD/own/$p/$n.framework/$n" -o own/$p/$n.framework/$n || bad=1; done < list.txt
uname -m
for x in t_mac t_ios o_mac o_ios; do case $x in t*) echo "== apple $x";; *) echo "== own $x";; esac; perl -e 'alarm 60; exec @ARGV or exit 127' ./$x 2>/dev/null || { echo "status $?"; bad=1; }; done
echo "== i"; perl -e 'alarm 20; exec @ARGV or exit 127' ./m 2>/dev/null; echo "== end"; exit $bad
