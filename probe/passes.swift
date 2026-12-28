// Copyright (C) 2026 Darling Developers
//
// The Wallet pass getters of UTType, looked up under the exact symbol names that programs import, with the identifiers
// and the conformances of macOS 26.
// Builds on a Mac: swiftc uttype_passes.swift
import Foundation
import UniformTypeIdentifiers

typealias Getter = @convention(thin) () -> UTType
var failures = 0

for (name, identifier, supertype) in [
    ("11_passBundle", "com.apple.pkpass", UTType.package),
    ("9_passData", "com.apple.pkpass-data", UTType.data),
    ("11_passesData", "com.apple.pkpasses-data", UTType.data),
] {
    guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$s22UniformTypeIdentifiers6UTTypeV\(name)ACvgZ") else {
        print("FAIL: \(name) is not exported"); failures += 1; continue
    }
    let type = unsafeBitCast(symbol, to: Getter.self)()
    let ok = type.identifier == identifier && type.conforms(to: supertype)
    print("\(ok ? "PASS" : "FAIL"): \(name)")
    if !ok { failures += 1 }
}
exit(failures == 0 ? 0 : 1)
