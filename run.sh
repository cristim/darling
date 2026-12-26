#!/bin/bash
# The attribute test against Apple's framework, then the sources under src/ built as a module of the same name:
# exports of both slices and both tests. Foundation finds a scope by the framework's path, so with this copy the
# "converted without naming the scope" and "priority of a part" checks are expected to fail on a Mac.
rc=0
swiftc tests/accessibility_attributes.swift -o apple || exit 1
echo "== apple"; ./apple | grep -v '^ok' || rc=1
mkdir -p arm64 x86_64
for a in arm64 x86_64; do
  swiftc -target $a-apple-macosx26.0 -swift-version 5 -O -parse-as-library -enable-library-evolution -module-name Accessibility \
    src/*.swift -emit-library -emit-module -emit-module-path $a/Accessibility.swiftmodule -Xlinker -install_name -Xlinker @rpath/libMine.dylib -o $a/libMine.dylib &
  pids="$pids $!"
done
for p in $pids; do wait $p || exit 1; done
for a in arm64 x86_64; do
  nm -gU $a/libMine.dylib | awk '{print $3}' | sort > $a/exports
  echo "== $a missing: $(sort wanted.txt | comm -23 - $a/exports | wc -l) of $(wc -l < wanted.txt)"; sort wanted.txt | comm -23 - $a/exports
done
cp $(uname -m)/exports exports-mine.txt
a=$(uname -m); clang -c tests/accessibility_announcement_receiver.m -o receiver.o
f="-target $a-apple-macosx26.0 -swift-version 5 -I $a -L $a -lMine -Xlinker -rpath -Xlinker $PWD/$a"
swiftc $f tests/accessibility_attributes.swift -o mine1 && { echo "== mine, attributes"; ./mine1 | grep -v '^ok'; }
swiftc $f tests/accessibility_announcement.swift receiver.o -Xlinker -export_dynamic -o mine2 && { echo "== mine, announcement"; ./mine2 | grep -v '^ok'; }
otool -L mine1 | grep -i -E "mine|accessibility"
echo "== done rc=$rc"; exit $rc
