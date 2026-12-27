#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; T=private_photosimaging.m; L="-framework AppKit -framework QuartzCore -framework CoreGraphics -framework Foundation -framework Accounts -framework CoreData"; clang -fno-objc-arc -w $T $L -o t || exit 1
P=System/Library/PrivateFrameworks
for n in PhotosImagingFoundation Geode; do p=$P/$n.framework; mkdir -p own/$p; X=; [ $n = Geode ] && X=own/$P/PhotosImagingFoundation.framework/PhotosImagingFoundation
 clang -fno-objc-arc -w -I. -fvisibility=hidden -dynamiclib src/$n.m $X $L -install_name "$PWD/own/$p/$n" -o own/$p/$n || exit 1; done
clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" $T $L -o t_own || exit 1
uname -m; clang -w w.m -framework Foundation -o w && ./w 2>/dev/null
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || bad=1
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || bad=1
echo "== end"; exit $bad
