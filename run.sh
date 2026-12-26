#!/bin/bash
# Builds the test against our own declaration and runs it against the Mac's framework.
cd "$(dirname "$0")/probe" || exit 1
a=$(uname -m); mkdir -p out
swiftc -enable-library-evolution -parse-as-library -emit-module -module-name TelephonyUtilities \
    -target $a-apple-macosx26.0 -emit-module-path out/TelephonyUtilities.swiftmodule TelephonyUtilities.swift || exit 1
cp TelephonyUtilities.tbd out/libTelephonyUtilities.tbd
swiftc -target $a-apple-macosx26.0 -I out -L out -lTelephonyUtilities -parse-as-library test.swift -o out/test.bin || exit 1
perl -e 'alarm 60; exec @ARGV' out/test.bin
