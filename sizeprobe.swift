import Foundation

// Size of the existential of one named protocol; the two protocols of our own calibrate the answer.
public protocol OwnClassBound: AnyObject { func a() }
public protocol OwnOpaque { func a() }
func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
func report(_ label: String, _ mangled: String) {
    guard let type = _typeByName(mangled) else { print("SY \(label): not found"); return }
    print("SY \(label): size \(_openExistential(type, do: size))")
}
report("own class-bound (want 16)", "9sizeprobe13OwnClassBound_p")
report("own opaque (want 40)", "9sizeprobe9OwnOpaque_p")
let path = "/System/Library/PrivateFrameworks/FaceTimeMacHelperCore.framework/FaceTimeMacHelperCore"
print("SY loaded \(dlopen(path, RTLD_NOW) != nil)")
report("MacHelper", "21FaceTimeMacHelperCore0cD0_p")
report("MacHelper, long spelling", "21FaceTimeMacHelperCore9MacHelper_p")
