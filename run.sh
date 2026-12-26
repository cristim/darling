#!/bin/bash
# one declaration, compiled with one difference at a time: does the option become a string in an NSDictionary?
export DEVELOPER_DIR=$(ls -d /Applications/Xcode_26*.app | sort -V | tail -1)/Contents/Developer
one() { # name, include line, modulemap attribute, swift flags, test import lines
  rm -rf w; mkdir -p w/m; cat > w/m/h.h <<H
$2
CF_IMPLICIT_BRIDGING_ENABLED
typedef CFStringRef Opt __attribute__((swift_wrapper(struct))) __attribute__((swift_name("DescriptionOption")));
CF_EXPORT const Opt OptFormat __attribute__((swift_name("DescriptionOption.format")));
CF_IMPLICIT_BRIDGING_DISABLED
H
  printf 'module Ours %s {\n header "h.h"\n export *\n}\n' "$3" > w/m/module.modulemap
  printf '#include "h.h"\nconst Opt OptFormat = CFSTR("format");\n' > w/m/h.c
  { printf "$5"; cat <<S
let d = [DescriptionOption.format: "x"] as NSDictionary
print("PROBE $1: raw=\(type(of: DescriptionOption.format.rawValue)) bridgeable=\(DescriptionOption.self is any _ObjectiveCBridgeable.Type) found=\(d["format"] != nil)")
S
  } > w/main.swift
  xcrun clang -c w/m/h.c -o w/h.o && xcrun swiftc $4 -I w/m w/main.swift w/h.o -o w/t 2> w/e && ./w/t || { echo "PROBE $1: does not build"; grep error: w/e | head -3; }
}
CF='#include <CoreFoundation/CoreFoundation.h>'; FF=$'#include <CoreFoundation/CoreFoundation.h>\n#ifdef __OBJC__\n#import <Foundation/Foundation.h>\n#endif'; I='import Foundation\nimport Ours\n'
one plain "$CF" "" "" "$I"
one foundation-header "$FF" "" "" "$I"
one system-module "$CF" "[system]" "" "$I"
one both "$FF" "[system]" "" "$I"
one cxx "$CF" "" "-cxx-interoperability-mode=default" "$I"
one swift5 "$CF" "" "-swift-version 5" "$I"
one swift6 "$CF" "" "-swift-version 6" "$I"
one import-order "$CF" "" "" 'import Ours\nimport Foundation\n'
exit 0
