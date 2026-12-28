// Kinds, superclasses and sizes of the HomeDataModel types that the Home application imports, by name. Then the values of
// what it reads first: is the shared object the same each time, and are two feature flags on.
import Darwin
import Foundation
import ObjectiveC
setvbuf(stdout, nil, _IOLBF, 0)
let h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/HomeDataModel.framework/HomeDataModel", RTLD_NOW)
print("load \(h != nil)")
func size<T>(_: T.Type) -> (Int, Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.alignment, MemoryLayout<T>.stride) }
func one(_ path: [(String, String)], _ suffix: String = "") {
	let label = path.map(\.0).joined(separator: ".") + " " + path.last!.1 + suffix
	guard let t = _typeByName("13HomeDataModel" + path.map { "\($0.0.count)\($0.0)\($0.1)" }.joined() + suffix) else { print("\(label): none"); return }
	let s = _openExistential(t, do: size)
	guard let c = t as? AnyClass else { print("\(label): size \(s.0) align \(s.1) hashable \(t is any Hashable.Type)"); return }
	var chain: [String] = [], k: AnyClass? = class_getSuperclass(c)
	while let x = k { chain.append(NSStringFromClass(x)); k = class_getSuperclass(x) }
	print("\(label): class, instance \(class_getInstanceSize(c)), superclasses \(chain.joined(separator: " > "))")
}
for c in ["DataModel", "HomeAppFeatures", "UIKitFeatures", "StateSnapshot", "DefaultThermostatSPIAdapter"] { for k in ["C", "V", "O"] { one([(c, k)]) } }
for k in ["V", "O"] { one([("StateSnapshot", "V"), ("UpdateType", k)]); one([("StateSnapshot", "V"), ("Coverage", k)]) }
one([("ThermostatSPIAdapter", "")], "_p")
print("done")
