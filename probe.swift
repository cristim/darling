import Foundation

setvbuf(stdout, nil, _IONBF, 0)

func describe<T>(_ type: T.Type) -> String {
    "size \(MemoryLayout<T>.size) stride \(MemoryLayout<T>.stride) align \(MemoryLayout<T>.alignment) trivial \(_isPOD(T.self))"
}

// Prints which of the buffer and the return registers the getter changed, and the first bytes of the one it used.
func call(_ label: String, _ symbol: String, size: Int) {
    guard let fn = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) else { print("SY \(label): symbol not found"); return }
    var buffer = [UInt8](repeating: 0xAA, count: 512)
    var regs = [UInt64](repeating: 0, count: 4)
    let address = buffer.withUnsafeMutableBytes { raw -> UInt in
        regs.withUnsafeMutableBufferPointer { out in callgetter(fn, raw.baseAddress!, out.baseAddress!) }
        return UInt(bitPattern: raw.baseAddress!)
    }
    let written = buffer.indices.filter { buffer[$0] != 0xAA }
    let poisoned = regs[1] == 0x5a5a && regs[2] == 0x5a5a && regs[3] == 0x5a5a
    let used = written.isEmpty ? withUnsafeBytes(of: regs[0]) { Array($0) } : Array(buffer)
    let bytes = used.prefix(max(size, 1)).map { String(format: "%02x", $0) }.joined(separator: " ")
    let r0 = regs[0] == 0x5a5a ? "poison" : regs[0] == UInt64(address) ? "buffer-address" : "changed"
    print("SY \(label): buffer \(written.isEmpty ? "untouched" : "written \(written.count) bytes, last offset \(written.last!)") r0 \(r0) r1-3 \(poisoned ? "poison" : "changed") bytes [\(bytes)]")
}

call("cal frozen", "$s3Cal6FrozenV3oneACvgZ", size: 4)
call("cal resilient", "$s3Cal9ResilientV3oneACvgZ", size: 4)

let paths = ["/System/Library/PrivateFrameworks/UniversalHID.framework/UniversalHID",
             "/Library/Developer/PrivateFrameworks/UniversalHID.framework/UniversalHID"]
var loaded = false
for (i, path) in paths.enumerated() where dlopen(path, RTLD_NOW) != nil {
    print("SY loaded candidate \(i)"); loaded = true; break
}
if !loaded { print("SY cannot load UniversalHID"); exit(1) }

var sizes: [String: Int] = [:]
for (name, mangled) in [("HIDEventType", "12UniversalHID12HIDEventTypeV"), ("ReportID", "12UniversalHID8ReportIDV"),
                        ("EventReportSenderID", "12UniversalHID19EventReportSenderIDV")] {
    guard let type = _typeByName(mangled) else { print("SY type \(name): not found"); continue }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    sizes[name] = size(type)
    print("SY type \(name): \(describe(type))")
}

for (member, mangled) in [("digitizer", "9digitizer"), ("scroll", "6scroll"), ("keyboard", "8keyboard"), ("pointer", "7pointer"), ("gameController", "14gameController")] {
    call("HIDEventType.\(member)", "$s12UniversalHID12HIDEventTypeV\(mangled)ACvgZ", size: sizes["HIDEventType"] ?? 8)
}
for mangled in ["15absolutePointer", "18appleVendorTopCase", "19appleVendorKeyboard", "6scroll", "7pointer", "8consumer", "8keyboard"] {
    call("ReportID.\(mangled.drop { $0.isNumber })", "$s12UniversalHID8ReportIDV\(mangled)ACvgZ", size: sizes["ReportID"] ?? 8)
}
