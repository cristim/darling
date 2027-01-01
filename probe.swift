// Asks the runtime for existential types of protocols that the names Games' main executable imports spell.
// Prints the mangled name we asked for and the size: 8 an Objective-C protocol, 16 class-bound, 40 not class-bound.
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
#if canImport(Combine)
import Combine
#endif

public protocol CtlClassBound: AnyObject {}
public protocol CtlOpaque {}
struct Plain {}

func sizeOf<T>(_ t: T.Type) -> String { "\(MemoryLayout<T>.size)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name + "_p") else { return "nil" }
    return _openExistential(t, do: sizeOf)
}

setvbuf(stdout, nil, _IONBF, 0)
// Controls: without exactly 16, 40, 16 (Actor), 16 (ObservableObject), 40 the run is void.
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\(me.utf8.count)\(me)"
print("SY control own class-bound", layout(own + "13CtlClassBound"))
print("SY control own plain", layout(own + "9CtlOpaque"))
print("SY control public class-bound Swift.Actor", layout("ScA"))
#if canImport(Combine)
print("SY dlopen Combine", dlopen("/System/Library/Frameworks/Combine.framework/Combine", RTLD_NOW) == nil ? "failed" : "ok")
print("SY control public class-bound Combine.ObservableObject", layout("7Combine16ObservableObject"))
#endif
print("SY control public plain Swift.CustomStringConvertible", layout("s23CustomStringConvertible"))

#if canImport(Darwin)
for f in ["GameStoreKit", "JetEngine", "_JetEngine_SwiftUI"] {
    print("SY dlopen", f, dlopen("/System/Library/PrivateFrameworks/\(f).framework/\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
#endif
let protocols = [
    "12GameStoreKit21DebugSettingsProvider",
    "12GameStoreKit25AppStateControllerFactory",
    "12GameStoreKit18AppStateController",
    "12GameStoreKit26AppStateDataSourceProtocol",
    "9JetEngine16IntentDispatcher",
    "9JetEngine11ActionModel",
    "9JetEngine14LanguageSource",
    "9JetEngine15IntentKindTable",
    "9JetEngine19DeepLinkIntentModel",
    "9JetEngine15FlowActionModel",
    "18_JetEngine_SwiftUI20MediaArtworkProtocol"
]
for name in protocols { print("SY protocol", name, layout(name)) }
print("SY done", protocols.count)
