// What FocusableOptions.all is. Calls, by name, getters that apps' main programs import; prints numbers and yes/no only.
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/System/Library/Frameworks/SwiftUI.framework/SwiftUI"
guard let library = dlopen(path, RTLD_NOW) else { print("library=not-loaded"); exit(1) }
guard let type = _typeByName("7SwiftUI16FocusableOptionsV") else { print("type=not-found"); exit(1) }

/// The value of a static property of the type, or nil when it has no getter of that name.
func member<T>(_ name: String, as _: T.Type) -> T? {
    guard let symbol = dlsym(library, "$s7SwiftUI16FocusableOptionsV\(name.utf8.count)\(name)ACvgZ") else { return nil }
    // A library built for evolution returns the value through a pointer. A frozen type would come back in
    // registers and leave the pattern in place.
    let size = MemoryLayout<T>.size
    let result = UnsafeMutablePointer<T>.allocate(capacity: 1)
    memset(result, 0xA5, size)
    let indirect = unsafeBitCast(symbol, to: (@convention(thin) () -> T).self)
    result.initialize(to: indirect())
    let untouched = UnsafeRawBufferPointer(start: result, count: size).allSatisfy { $0 == 0xA5 }
    if size > 0, untouched { print("abi=direct (not read)"); exit(1) }
    return result.move()
}

func inspect<S: OptionSet>(_ all: S) {
    if let raw = all.rawValue as? Int { print("all.rawValue=\(raw)") }
    else if let raw = all.rawValue as? UInt { print("all.rawValue=\(raw)") }
    else { print("all.rawValue=type \(Swift.type(of: all.rawValue))") }
    print("all.isEmpty=\(all.isEmpty)")
    var union = S()
    for name in ["fromMouse", "platformItemDrawsFocusRingMask"] {
        guard let value = openMember(name, as: S.self) else { print("\(name)=no-getter"); continue }
        union.formUnion(value)
        print("\(name).rawValue=\(value.rawValue) in-all=\(all.isSuperset(of: value))")
    }
    print("all==union-of-known=\(all == union)")
}

func openMember<T>(_ name: String, as type: T.Type) -> T? { member(name, as: type) }

func run<T>(_ type: T.Type) {
    print("size=\(MemoryLayout<T>.size) stride=\(MemoryLayout<T>.stride)")
    guard let all = member("all", as: T.self) else { print("all=no-getter"); exit(1) }
    guard let set = (all as Any) as? any OptionSet else { print("OptionSet=no"); return }
    print("OptionSet=yes")
    inspect(set)
}

_openExistential(type, do: run)
