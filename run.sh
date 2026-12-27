#!/bin/bash
cd "$(dirname "$0")" || exit 1
bad=0; P=/System/Library/PrivateFrameworks
clang -w maps_small_libraries.m -framework Foundation -o t || exit 1
echo "== maps_small_libraries"; perl -e 'alarm 60; exec @ARGV' ./t || bad=1
clang -w -dynamiclib -fvisibility=hidden mine/MapsSupport.m mine/a.m -framework Foundation -o msp.dylib || exit 1
clang -w -dynamiclib -fvisibility=hidden mine/VirtualGarage.m mine/b.m -framework Foundation -o vg.dylib || exit 1
clang -w geo.m -framework Foundation -o geo || exit 1
LIB=$P/MapsSupport.framework/MapsSupport VG=$P/VirtualGarage.framework/VirtualGarage ./geo > apple.txt 2>&1
LIB=$PWD/msp.dylib VG=$PWD/vg.dylib ./geo 2>/dev/null > mine.txt
echo "== geo lines $(wc -l < apple.txt) $(wc -l < mine.txt), differences:"; diff apple.txt mine.txt
echo "== end"
exit $bad
