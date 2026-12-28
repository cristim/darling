import AppKit
import Foundation

dlopen("/usr/lib/swift/libswiftAppKit.dylib", RTLD_NOW)

let prefix = "$sSo31_NSTextFormattingViewControllerC6AppKitE"
for suffix in ["8delegateAbCE8Delegate_pSgvs", "8delegateAbCE8Delegate_pSgvg", "8DelegateMp",
        "8DelegateP05_textbcD0_10controlForSo9NSControlCSgAB_So01_abcD12ComponentKeyatFTq",
        "8DelegateP026_disabledComponentsForTextbcD0yShySo01_abcD12ComponentKeyaGABFTq"] {
    let found = dlsym(UnsafeMutableRawPointer(bitPattern: -2), prefix + suffix) != nil
    print("\(found ? "PASS" : "FAIL") \(prefix + suffix)")
}
func size<T>(_ type: T.Type) -> Int { MemoryLayout<T>.size }
if let type = _typeByName("So31_NSTextFormattingViewControllerC6AppKitE8Delegate_p") {
    print("PASS delegate existential size \(_openExistential(type, do: size))")
} else { print("FAIL no delegate type") }
let overlay = dlopen("/System/Library/Frameworks/_AppIntents_AppKit.framework/_AppIntents_AppKit", RTLD_NOW)
let provider = "$sSo6NSViewC012_AppIntents_B3KitE26appEntityUIElementProviderSay0bC00bfG0VGAB_AE0bF17UIElementsContextVtcSgvs"
print("\(overlay != nil && dlsym(overlay, provider) != nil ? "PASS" : "FAIL") provider setter, overlay loaded \(overlay != nil)")
