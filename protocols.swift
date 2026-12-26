import Foundation
setvbuf(stdout, nil, _IONBF, 0)
let base = "/System/iOSSupport/System/Library/PrivateFrameworks/"
for f in ["PromotedContent", "PromotedContentUI"] { print("P \(f) loaded \(dlopen("\(base)\(f).framework/\(f)", RTLD_NOW) != nil)") }
public protocol Free {}; public protocol Bound: AnyObject {}
// Swift's ABI: a context descriptor starts with its flags; bit 16 of a protocol's is 0 when only classes conform.
func show(_ name: String, _ symbol: String) {
    guard let d = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) else { print("P \(name): no descriptor"); return }
    let flags = d.load(as: UInt32.self); print("P \(name): kind \(flags & 31), \(flags >> 16 & 1 == 0 ? "class-only" : "any type"), requirements \(d.load(fromByteOffset: 16, as: UInt32.self))")
}
show("control Free", "$s1t4FreeMp"); show("control Bound", "$s1t5BoundMp")
let ui = "$s17PromotedContentUI", pc = "$s15PromotedContent"
for n in ["ModalAdDelegate", "MetricsViewReadyDelegate", "MetricsViewImpressionDelegate", "InteractionPresentationDelegate"] { show(n, "\(ui)\(n.utf8.count)\(n)Mp") }
for n in ["DiagnosticMetricsHelping", "MediaMetricsHelping", "PromotableVideoRepresentation"] { show(n, "\(pc)\(n.utf8.count)\(n)Mp") }
