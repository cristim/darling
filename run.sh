#!/bin/bash
# Builds the probe and the test against our own declaration and runs both against the Mac's framework.
cd "$(dirname "$0")/probe" || exit 1
a=$(uname -m); mkdir -p out/compose
swiftc -enable-library-evolution -parse-as-library -emit-module -module-name TelephonyUtilities \
    -target $a-apple-macosx26.0 -emit-module-path out/TelephonyUtilities.swiftmodule TelephonyUtilities.swift || exit 1
cp TelephonyUtilities.tbd out/libTelephonyUtilities.tbd; cp compose.swift out/compose/main.swift
flags="-target $a-apple-macosx26.0 -I out -L out -lTelephonyUtilities"
swiftc $flags out/compose/main.swift -o out/compose.bin > out/compose.log 2>&1 & c=$!
swiftc $flags -parse-as-library test.swift -o out/test.bin > out/test.log 2>&1 & t=$!
wait $c || cat out/compose.log; wait $t || cat out/test.log
bad=0
for p in compose test; do
    echo "=== $p"; perl -e 'alarm 60; exec @ARGV' out/$p.bin 2>&1; rc=$?; echo "exit $rc"; [ $rc = 0 ] || bad=1
done
exit $bad
