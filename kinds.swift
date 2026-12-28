// Asks the runtime about two protocol names we already hold. Prints sizes and yes/no only.
import Darwin

protocol CtlClassBound: AnyObject {}
protocol CtlOpaque {}
struct Plain {}
func sizeOf<T>(_ t: T.Type) -> String { "\(MemoryLayout<T>.size)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name) else { return "nil" }
    return _openExistential(t, do: sizeOf)
}
setvbuf(stdout, nil, _IONBF, 0)
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\(me.utf8.count)\(me)"
print("SY control class-bound", layout(own + "13CtlClassBound_p"), "opaque", layout(own + "9CtlOpaque_p"))
print("SY dlopen", dlopen("/System/Library/PrivateFrameworks/GameCenterUI.framework/GameCenterUI", RTLD_NOW) == nil ? "failed" : "ok")
print("SY kind NavigationProxy", layout("12GameCenterUI0aB15NavigationProxy_p"))
print("SY kind ProductNavigationProxy", layout("12GameCenterUI0aB22ProductNavigationProxy_p"))
