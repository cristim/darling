// Mac build of uttype_passes.swift for this proof: the SDK does not declare the getters, so they are named by symbol.
import Foundation
import UniformTypeIdentifiers

@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV11_passBundleACvgZ") func passBundle() -> UTType
@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV9_passDataACvgZ") func passData() -> UTType
@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV11_passesDataACvgZ") func passesData() -> UTType

var failures = 0
func check(_ type: UTType, _ identifier: String, _ supertype: UTType, _ other: UTType, _ label: String) {
    let ok = type.identifier == identifier && type.conforms(to: supertype) && !type.conforms(to: other)
    print(ok ? "ok:" : "FAIL:", label)
    if !ok { failures += 1 }
}
check(passBundle(), "com.apple.pkpass", .package, .data, "_passBundle")
check(passData(), "com.apple.pkpass-data", .data, .package, "_passData")
check(passesData(), "com.apple.pkpasses-data", .data, .package, "_passesData")
print(failures == 0 ? "PASS" : "\(failures) failed")
exit(failures == 0 ? 0 : 1)
