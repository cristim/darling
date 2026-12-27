#!/bin/bash
cd "$(dirname "$0")" || exit 1
S=$(xcrun --show-sdk-path); K="-target x86_64-apple-ios26.0-macabi -isysroot $S -iframework $S/System/iOSSupport/System/Library/Frameworks"; bad=0
clang -w geoservices.m -framework Foundation -o geoservices || bad=1
clang -w mapssuggestions.m -framework Foundation -framework CoreLocation -o mapssuggestions || bad=1
clang -fno-objc-arc -w $K mapsui.m -framework Foundation -framework CoreGraphics -o mapsui || bad=1
clang -fno-objc-arc -w appsupportui_layout.m -framework Foundation -framework CoreGraphics -framework AppKit -o layout-macos || bad=1
clang -fno-objc-arc -w -DAPPSUPPORTUI_CATALYST $K appsupportui_layout.m -framework Foundation -framework CoreGraphics -framework UIKit -o layout-catalyst || bad=1
clang -fno-objc-arc -w communicationsfilter.m -framework Foundation -o communicationsfilter || bad=1
# The lines of a failed check are cut, so that no text of macOS gets into this log.
for t in communicationsfilter geoservices mapssuggestions mapsui layout-macos layout-catalyst; do [ -x $t ] || { echo "== $t was not built"; bad=1; continue; }; perl -e 'alarm 60; exec @ARGV' ./$t > $t.out 2>/dev/null; r=$?; [ $r = 0 ] || bad=1; echo "== $t status $r lines $(wc -l < $t.out)"; cut -c1-24 $t.out | grep -E '^(PASS|FAIL)' | sort | uniq -c; done
exit $bad
