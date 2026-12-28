import AppKit

let prefix = "$sSo31_NSTextFormattingViewControllerC6AppKitE"
for suffix in ["8delegateAbCE8Delegate_pSgvs", "8delegateAbCE8Delegate_pSgvg", "8DelegateMp",
        "8DelegateP05_textbcD0_10controlForSo9NSControlCSgAB_So01_abcD12ComponentKeyatFTq",
        "8DelegateP026_disabledComponentsForTextbcD0yShySo01_abcD12ComponentKeyaGABFTq"] {
    let found = dlsym(UnsafeMutableRawPointer(bitPattern: -2), prefix + suffix) != nil
    print("\(found ? "PASS" : "FAIL") \(prefix + suffix)")
}
func size<T>(_ type: T.Type) -> Int { MemoryLayout<T>.size }
if let type = _typeByName("So31_NSTextFormattingViewControllerC6AppKitE8Delegate_p") {
    print("PASS delegate existential size \(size(type))")
} else { print("FAIL no delegate type") }
