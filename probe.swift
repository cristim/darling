// Asks the runtime about types whose names we already hold. Prints our names, yes/no and sizes only.
#if canImport(Darwin)
import AppKit
import Darwin
#else
import Glibc
#endif

protocol CtlClassBound: AnyObject {}
protocol CtlOpaque {}
struct CtlBox<T> {}
struct CtlEqBox<T: Equatable> {}
struct Plain {}
struct Eq: Equatable {}
struct Ha: Hashable {}
struct Co: Codable {}
final class Cls {}
final class Hcls: Hashable {
    static func == (l: Hcls, r: Hcls) -> Bool { l === r }
    func hash(into h: inout Hasher) {}
}

func sizeOf<T>(_ t: T.Type) -> String { "\(MemoryLayout<T>.size) align=\(MemoryLayout<T>.alignment)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name) else { return "nil" }
    return _openExistential(t, do: sizeOf)
}
func found(_ name: String) -> String { _typeByName(name) == nil ? "nil" : "ok" }
let args: [(String, Any.Type)] = [("plain", Plain.self), ("equatable", Eq.self), ("hashable", Ha.self), ("codable", Co.self), ("class", Cls.self), ("hashclass", Hcls.self)]
#if canImport(Darwin)
let objcArgs: [(String, Any.Type)] = [("nsobject", NSObject.self), ("nsview", NSView.self)]
#else
let objcArgs: [(String, Any.Type)] = []
#endif
func mangled(_ t: Any.Type) -> String { _mangledTypeName(t)! }
func bound(_ base: String, _ nested: Bool, _ list: [String]) -> String {
    let resolved = _typeByName(base + "y" + (nested ? "_" : "") + list.joined() + "G")
    return resolved == nil ? "nil" : "ok"
}

setvbuf(stdout, nil, _IONBF, 0)
// Controls: without these exact answers the run is void.
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\(me.utf8.count)\(me)"
print("SY control class-bound", layout(own + "13CtlClassBound_p"))
print("SY control opaque", layout(own + "9CtlOpaque_p"))
var box = mangled(CtlBox<Int>.self), eqbox = mangled(CtlEqBox<Int>.self)
box.removeLast(4); eqbox.removeLast(4)
print("SY control box plain", bound(box, false, [mangled(Plain.self)]))
print("SY control eqbox plain", bound(eqbox, false, [mangled(Plain.self)]))
print("SY control eqbox equatable", bound(eqbox, false, [mangled(Eq.self)]))

#if canImport(Darwin)
for f in ["JetEngine", "JetUI"] {
    print("SY dlopen", f, dlopen("/System/Library/PrivateFrameworks/\(f).framework/\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
#endif
let generics: [(String, String, Int, Bool)] = [
    ("JetEngine.ActionDispatcher", "9JetEngine16ActionDispatcherV", 1, false),
    ("JetEngine.AsyncEvent", "9JetEngine10AsyncEventC", 1, false),
    ("JetEngine.DiffableLens", "9JetEngine12DiffableLensV", 1, false),
    ("JetEngine.EventSubscription", "9JetEngine17EventSubscriptionV", 1, false),
    ("JetEngine.MetricsFieldsContext.Property", "9JetEngine20MetricsFieldsContextV8PropertyV", 1, true),
    ("JetEngine.PreferenceKey", "9JetEngine13PreferenceKeyV", 1, false),
    ("JetEngine.Promise", "9JetEngine7PromiseC", 1, false),
    ("JetEngine.ReadOnlyLens", "9JetEngine12ReadOnlyLensV", 1, false),
    ("JetEngine.StateLens", "9JetEngine9StateLensV", 1, false),
    ("JetEngine.StatePath", "9JetEngine9StatePathV", 1, false),
    ("JetEngine.SyncEvent", "9JetEngine9SyncEventC", 1, false),
    ("JetEngine.TransientStateStore", "9JetEngine19TransientStateStoreC", 1, false),
    ("JetEngine.WritableStateLens", "9JetEngine17WritableStateLensV", 1, false),
    ("JetUI.CollectionContent", "5JetUI17CollectionContentC", 2, false),
    ("JetUI.DiffableDataStatePresenter", "5JetUI26DiffableDataStatePresenterC", 1, false),
    ("JetUI.ReusePool", "5JetUI9ReusePoolV", 1, false),
    ("JetUI.ViewRecycler", "5JetUI12ViewRecyclerV", 1, false)
]
for (name, base, count, nested) in generics {
    for (label, a) in args + objcArgs {
        let list = [String](repeating: mangled(a), count: count)
        print("SY generic", name, count, label, bound(base, nested, list))
    }
}
print("SY generic ActionDispatcher graph", bound("9JetEngine16ActionDispatcherV", false, ["9JetEngine15BaseObjectGraphC"]))
for (label, a) in objcArgs { print("SY mangled", label, mangled(a)) }
print("SY done")
