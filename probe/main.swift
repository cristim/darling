// The size of `any P` for a protocol known only by its descriptor symbol: 16 is class-only, 40 is not.
import AppKit
import Foundation

public protocol Klass: AnyObject {}
public protocol Plain {}
struct S: Plain {}
final class C: Klass {}
let keep: [Any] = [C() as any Klass, S() as any Plain]

@_silgen_name("swift_getTypeByMangledNameInContext")
func typeByName(_ name: UnsafePointer<UInt8>, _ length: UInt, _ context: UnsafeRawPointer?, _ arguments: UnsafeRawPointer?) -> UnsafeRawPointer?

func size(_ symbol: String) -> Int {
    guard let descriptor = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol) else { return -1 }
    let buffer = UnsafeMutableRawPointer.allocate(byteCount: 32, alignment: 16)
    memset(buffer, 0, 32)
    buffer.storeBytes(of: UnsafeRawPointer(descriptor), toByteOffset: 16, as: UnsafeRawPointer.self)
    buffer.storeBytes(of: 2, as: UInt8.self)
    var offset = Int32(15)
    memcpy(buffer + 1, &offset, 4)
    memcpy(buffer + 5, "_p", 2)
    guard let metadata = typeByName(buffer.assumingMemoryBound(to: UInt8.self), 7, nil, nil) else { return -2 }
    func measure<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    return _openExistential(unsafeBitCast(metadata, to: Any.Type.self), do: measure)
}

for path in ["/System/Library/Frameworks/AppKit.framework/AppKit", "/usr/lib/swift/libswiftAppKit.dylib"] { _ = dlopen(path, RTLD_NOW) }
let klass = size("$s5probe5KlassMp"), plain = size("$s5probe5PlainMp")
print(klass == 16 ? "PASS" : "FAIL", "control, class-only:", klass)
print(plain == 40 ? "PASS" : "FAIL", "control, any type:", plain)
let ours = size("$sSo31_NSTextFormattingViewControllerC6AppKitE8DelegateMp")
print(ours == 16 ? "PASS" : "FAIL", "text formatting delegate:", ours)
exit(klass == 16 && plain == 40 && ours == 16 ? 0 : 1)
