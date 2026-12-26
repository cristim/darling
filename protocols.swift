import Foundation
import ObjectiveC
setvbuf(stdout, nil, _IONBF, 0)
let base = "/System/iOSSupport/System/Library/PrivateFrameworks/"
for f in ["PromotedContent", "PromotedContentUI"] { print("P \(f) loaded \(dlopen("\(base)\(f).framework/\(f)", RTLD_NOW) != nil)") }
@objc public protocol Known { func f() }
final class Conforms: Known { func f() {} }
print("P control \(Conforms() as Known)")
for (module, protocols) in [("t", ["Known", "Unknown"]), ("PromotedContentUI", ["ModalAdDelegate", "MetricsViewReadyDelegate", "MetricsViewImpressionDelegate", "InteractionPresentationDelegate"]), ("PromotedContent", ["DiagnosticMetricsHelping", "MediaMetricsHelping", "PromotableVideoRepresentation"])] {
    for p in protocols {
        let found = ["_TtP\(module.utf8.count)\(module)\(p.utf8.count)\(p)_", "\(module).\(p)", p].filter { (s: String) -> Bool in objc_getProtocol(s) != nil }
        print("P \(module).\(p): Objective-C protocol \(found)")
    }
}
// Every Objective-C protocol whose name mentions one of the two modules.
var n: UInt32 = 0; if let all = objc_copyProtocolList(&n) { for i in 0..<Int(n) { let s = String(cString: protocol_getName(all[i])); if s.contains("PromotedContent") { print("P listed \(s)") } } }
