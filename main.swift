import Foundation
import UniformTypeIdentifiers

// Sizes of the existentials of named protocols (16 bytes: class-bound with one table, 8: class-bound without a table, 40: not),
// and the identifiers that three named UTType getters give.
public protocol OwnClassBound: AnyObject { func a() }
public protocol OwnOpaque { func a() }
func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
func report(_ label: String, _ mangled: String) {
    guard let type = _typeByName(mangled) else { print("SY \(label): not found"); return }
    print("SY \(label): size \(_openExistential(type, do: size))")
}
report("own class-bound (want 16)", "4main13OwnClassBound_p")
report("own opaque (want 40)", "4main9OwnOpaque_p")
for (library, names) in [("AppState", ["AppStateDataSource", "DeviceAppFetcher", "UpdateRegistry", "RegulatoryLogger"]), ("TeaDB", ["ColumnType", "QueryValueType"])] {
    print("SY loaded \(library) \(dlopen("/System/Library/PrivateFrameworks/\(library).framework/\(library)", RTLD_NOW) != nil)")
    for name in names { report("\(library).\(name)", "\(library.count)\(library)\(name.count)\(name)_p") }
}

@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV9_passDataACvgZ") func passData() -> UTType
@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV11_passBundleACvgZ") func passBundle() -> UTType
@_silgen_name("$s22UniformTypeIdentifiers6UTTypeV11_passesDataACvgZ") func passesData() -> UTType
func present(_ symbol: String) -> Bool { dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) != nil }
if present("$s22UniformTypeIdentifiers6UTTypeV9_passDataACvgZ") { let t = passData(); print("SY _passData \(t.identifier) declared \(t.isDeclared) data \(t.conforms(to: .data)) package \(t.conforms(to: .package))") } else { print("SY _passData absent") }
if present("$s22UniformTypeIdentifiers6UTTypeV11_passBundleACvgZ") { let t = passBundle(); print("SY _passBundle \(t.identifier) declared \(t.isDeclared) data \(t.conforms(to: .data)) package \(t.conforms(to: .package))") } else { print("SY _passBundle absent") }
if present("$s22UniformTypeIdentifiers6UTTypeV11_passesDataACvgZ") { let t = passesData(); print("SY _passesData \(t.identifier) declared \(t.isDeclared) data \(t.conforms(to: .data)) package \(t.conforms(to: .package))") } else { print("SY _passesData absent") }
