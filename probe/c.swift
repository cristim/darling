import Foundation
import UniformTypeIdentifiers

typealias Getter = @convention(thin) () -> UTType
let guesses = ["com.apple.pkpass", "com.apple.pkpass-bundle", "com.apple.pkpass-data", "com.apple.pkpasses",
    "com.apple.pkpasses-data", "com.apple.pkpass.bundle", "com.apple.pkpass.data", "com.apple.pkpass-package",
    "com.apple.passbook.pass", "com.apple.pkpasses.data"]
for name in ["11_passBundle", "9_passData", "11_passesData"] {
    guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$s22UniformTypeIdentifiers6UTTypeV\(name)ACvgZ") else {
        print("FAIL \(name) no symbol"); continue
    }
    let type = unsafeBitCast(symbol, to: Getter.self)()
    for (index, guess) in guesses.enumerated() where type.identifier == guess { print("PASS \(name) equal guess \(index)") }
    print("PASS \(name) length \(type.identifier.count) declared \(type.isDeclared) dynamic \(type.isDynamic)")
    for parent in [UTType.data, .package, .directory, .zip, .archive, .content, .compositeContent] {
        print("PASS \(name) conforms \(parent.identifier) \(type.conforms(to: parent))")
    }
}
