import Foundation

protocol Bound: AnyObject {}
protocol Opaque {}

func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
func byName(_ name: String) -> String {
    guard let type = _typeByName(name) else { return "fail" }
    return String(_openExistential(type, do: size))
}

print("SY size direct bound=\(MemoryLayout<any Bound>.size) opaque=\(MemoryLayout<any Opaque>.size)")
print("SY size by-name bound=\(byName("5probe5Bound_p")) opaque=\(byName("5probe6Opaque_p"))")
let loaded = dlopen("/System/Library/PrivateFrameworks/Feedback.framework/Feedback", RTLD_NOW) != nil
print("SY size loaded=\(loaded ? "pass" : "fail")")
print("SY size delegate=\(byName("8Feedback31FBKEvaluationControllerDelegate_p"))")
print("SY size base=\(byName("8Feedback35FBKEvaluationControllerDelegateBase_p"))")
