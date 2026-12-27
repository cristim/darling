#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; T=private_stub_photos2.m; L="-framework AppKit -framework QuartzCore -framework CoreGraphics -framework Foundation"; clang -fno-objc-arc -w $T $L -o t || exit 1
P=System/Library/PrivateFrameworks
for n in UXKit Tungsten Mondrian GridZero LibraryRepair NeutrinoCore PhotoFoundation PhotosPlayer PhotosUIPrivate; do p=$P/$n.framework; mkdir -p own/$p; X=; [ $n = Mondrian ] && X=own/$P/UXKit.framework/UXKit; [ $n = GridZero ] && X=own/$P/Tungsten.framework/Tungsten
 clang -fno-objc-arc -w -I. -fvisibility=hidden -dynamiclib src/$n.m $X $L -install_name "$PWD/own/$p/$n" -o own/$p/$n || exit 1; done
clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" $T $L -o t_own || exit 1
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
