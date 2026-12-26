import Foundation
func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
setvbuf(stdout, nil, _IONBF, 0)
let base = "/System/iOSSupport/System/Library/PrivateFrameworks/"
for f in ["PromotedContent", "PromotedContentUI"] { print("P \(f) loaded \(dlopen("\(base)\(f).framework/\(f)", RTLD_NOW) != nil)") }
let names = ["17PromotedContentUI": ["ModalAdDelegate", "MetricsViewReadyDelegate", "MetricsViewImpressionDelegate", "InteractionPresentationDelegate"], "15PromotedContent": ["DiagnosticMetricsHelping", "MediaMetricsHelping", "PromotableVideoRepresentation"]]
// Known answers first: a class-only protocol takes 16 bytes, another one 40.
protocol Free {}; protocol Bound: AnyObject {}
print("P control: free \(MemoryLayout<any Free>.size), class-only \(MemoryLayout<any Bound>.size)")
for (module, protocols) in names.sorted(by: { $0.key < $1.key }) { for p in protocols {
    guard let t = _typeByName("\(module)\(p.utf8.count)\(p)_p") else { print("P \(p): not found"); continue }
    print("P \(t): \(_openExistential(t, do: size)) bytes")
} }
