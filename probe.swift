import Foundation

setvbuf(stdout, nil, _IONBF, 0)

// Size, stride, alignment and triviality from the type's value witness table (Swift ABI).
func layout(_ type: Any.Type) -> (size: Int, text: String) {
    let witnesses = unsafeBitCast(type, to: UnsafeRawPointer.self).load(fromByteOffset: -8, as: UnsafeRawPointer.self)
    let size = witnesses.load(fromByteOffset: 64, as: Int.self)
    let stride = witnesses.load(fromByteOffset: 72, as: Int.self)
    let flags = witnesses.load(fromByteOffset: 80, as: UInt32.self)
    return (size, "size \(size) stride \(stride) align \((flags & 0xff) + 1) trivial \(flags & 0x10000 == 0)")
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

print("SY cal layout UInt32: \(layout(UInt32.self).text)")
call("cal frozen", "$s3Cal6FrozenV3oneACvgZ", size: 4)
call("cal resilient", "$s3Cal9ResilientV3oneACvgZ", size: 4)

// A getter of a small frozen struct takes self as a plain argument: checked on our own type before it is used.
func word(_ symbol: String, _ selves: [UInt32]) {
    guard let fn = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) else { print("SY \(symbol): not found"); return }
    let getter = unsafeBitCast(fn, to: (@convention(c) (UInt32) -> UInt).self)
    print("SY \(symbol.hasPrefix("$s3Cal") ? "cal twice" : "maskValue") of \(selves): \(selves.map { String(getter($0), radix: 16) })")
}
word("$s3Cal6FrozenV5twiceSuvg", [21, 0x11223344])

let paths = ProcessInfo.processInfo.environment["HIDPATH"].map { [$0] }
    ?? ["/System/Library/PrivateFrameworks/UniversalHID.framework/UniversalHID",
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
    let found = layout(type)
    sizes[name] = found.size
    print("SY type \(name): \(found.text)")
}

for (member, mangled) in [("digitizer", "9digitizer"), ("scroll", "6scroll"), ("keyboard", "8keyboard"), ("pointer", "7pointer"), ("gameController", "14gameController")] {
    call("HIDEventType.\(member)", "$s12UniversalHID12HIDEventTypeV\(mangled)ACvgZ", size: sizes["HIDEventType"] ?? 8)
}
for mangled in ["15absolutePointer", "18appleVendorTopCase", "19appleVendorKeyboard", "6scroll", "7pointer", "8consumer", "8keyboard"] {
    call("ReportID.\(mangled.drop { $0.isNumber })", "$s12UniversalHID8ReportIDV\(mangled)ACvgZ", size: sizes["ReportID"] ?? 8)
}
// Only with the 4-byte layout is the raw number a valid self.
if sizes["HIDEventType"] == 4 { word("$s12UniversalHID12HIDEventTypeV9maskValueSuvg", [3, 6, 11, 17, 35]) }
