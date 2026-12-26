#!/bin/bash
# Builds the probes against our own declaration and runs them against the Mac's framework.
cd "$(dirname "$0")/probe" || exit 1
a=$(uname -m); mkdir -p out
swiftc -enable-library-evolution -parse-as-library -emit-module -module-name TelephonyUtilities \
    -target $a-apple-macosx26.0 -emit-module-path out/TelephonyUtilities.swiftmodule TelephonyUtilities.swift || exit 1
cp TelephonyUtilities.tbd out/libTelephonyUtilities.tbd
for t in metadata compose; do
    echo "=== $t"
    mkdir -p out/$t && cp $t.swift out/$t/main.swift
    swiftc -target $a-apple-macosx26.0 -I out out/$t/main.swift -L out -lTelephonyUtilities -o out/$t.bin || continue
    perl -e 'alarm 60; exec @ARGV' out/$t.bin 2>&1; echo "exit $?"
done
true
