#!/bin/bash
# The probe and the test against Apple's framework; then src/ as a module of the same name on Apple's Objective-C classes.
rc=0; swiftc probe.swift -o probe & p1=$!; swiftc tests/accessibility_chart_swift.swift -o apple & p2=$!
for a in arm64 x86_64; do mkdir -p $a; swiftc -target $a-apple-macosx26.0 -swift-version 5 -O -parse-as-library -enable-library-evolution -module-name Accessibility -import-underlying-module src/*.swift -emit-library -emit-module -emit-module-path $a/Accessibility.swiftmodule -Xlinker -install_name -Xlinker @rpath/libMine.dylib -framework Accessibility -o $a/libMine.dylib & p3="$p3 $!"; done
wait $p1 && { echo "== probe"; ./probe; for m in inverted nilgrid nanrange; do echo "-- $m"; ./probe $m 2>&1 | grep -v "^[0-9]* *0x" | head -8; done; }
wait $p2 && { echo "== apple"; ./apple | grep -v '^ok'; } || rc=1
for p in $p3; do wait $p || rc=1; done
for a in arm64 x86_64; do nm -gU $a/libMine.dylib | awk '{print $3}' | sort > $a/exports; echo "== $a missing: $(sort wanted.txt | comm -23 - $a/exports | wc -l) of $(wc -l < wanted.txt)"; sort wanted.txt | comm -23 - $a/exports; echo "extra:"; sort wanted.txt | comm -13 - $a/exports; done
a=$(uname -m); swiftc -target $a-apple-macosx26.0 -swift-version 5 -I $a -L $a -lMine -Xlinker -rpath -Xlinker $PWD/$a tests/accessibility_chart_swift.swift -o mine && { echo "== mine"; ./mine | grep -v '^ok'; } || rc=1
f="-target $a-apple-macosx26.0 -swift-version 5 -I $a -L $a -lMine -Xlinker -rpath -Xlinker $PWD/$a"
swiftc probe2.swift -o p2a & swiftc $f probe2.swift -o p2m & swiftc client.swift -o cl & wait
echo "== probe2 apple"; ./p2a; for m in inverted nan; do ./p2a $m > o.txt 2>&1; echo "$m rc=$? $(head -c 200 o.txt)"; done
echo "== probe2 mine"; ./p2m | grep -v dlsym; for m in inverted nan; do ./p2m $m > o.txt 2>&1; echo "$m rc=$? $(head -c 200 o.txt)"; done
echo "== client binds"; ./cl; nm -u cl | grep 13AccessibilityE
echo "== mine at -Onone"; swiftc -target $a-apple-macosx26.0 -swift-version 5 -Onone -parse-as-library -enable-library-evolution -module-name Accessibility -import-underlying-module src/*.swift -emit-library -framework Accessibility -o none.dylib; nm -gU none.dylib | awk '{print $3}' | sort > none.exports; sort wanted.txt | comm -23 - none.exports | wc -l
echo "== done rc=$rc"; exit $rc
