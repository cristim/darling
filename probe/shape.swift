// Kinds, superclasses, conformances and enum values. Prints sizes and equal/not equal only.
import AppKit
import Foundation
import SwiftUI

public protocol Klass: AnyObject {}
public protocol Plain {}
@objc public protocol Dynamic {}
final class K: NSObject, Klass, Plain, Dynamic {}
let keep: [Any] = [K() as any Klass, K() as any Plain, K() as any Dynamic]

_ = dlopen("/System/Library/PrivateFrameworks/Settings.framework/Settings", RTLD_NOW)
_ = dlopen("/System/Library/Frameworks/ExtensionFoundation.framework/ExtensionFoundation", RTLD_NOW)
let all = UnsafeMutableRawPointer(bitPattern: -2)
func symbol(_ s: String) -> UnsafeMutableRawPointer? { dlsym(all, s) }
func named(_ kind: String, _ name: String) -> String { "8Settings\(name.utf8.count)\(name)\(kind)" }
func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
func existential(_ mangled: String) -> Int {
    guard let t = _typeByName(mangled) else { return -1 }
    return _openExistential(t, do: size)
}
print("control sizes (16 40 8):", existential("5probe5Klass_p"), existential("5probe5Plain_p"), existential("5probe7Dynamic_p"))
for n in ["SettingsHostNavigationProtocol", "SettingsPrivateHostProtocol", "SettingsPrivateProtocol",
          "SettingsHostServiceProvider", "SettingsAccessoryViewProtocol"] {
    let m = "$s" + named("Mp", n)
    let objc = ["_TtP8Settings\(n.utf8.count)\(n)_", n, "Settings.\(n)"].map { NSProtocolFromString($0) != nil || objc_getProtocol($0) != nil }
    print("protocol", n, "descriptor", symbol(m) != nil, "size", existential(named("_p", n)), "objc(tt,plain,dotted)", objc)
}

func conformances(_ t: Any.Type) -> String {
    var r: [String] = []
    if t is any Decodable.Type { r.append("Decodable") }
    if t is any Encodable.Type { r.append("Encodable") }
    if t is any Equatable.Type { r.append("Equatable") }
    if t is any Hashable.Type { r.append("Hashable") }
    if t is any CustomStringConvertible.Type { r.append("CustomStringConvertible") }
    if t is any Identifiable.Type { r.append("Identifiable") }
    if t is any ObservableObject.Type { r.append("ObservableObject") }
    if t is any RawRepresentable.Type { r.append("RawRepresentable") }
    if t is any CaseIterable.Type { r.append("CaseIterable") }
    if t is any Error.Type { r.append("Error") }
    if t is any View.Type { r.append("View") }
    if t is any NSViewRepresentable.Type { r.append("NSViewRepresentable") }
    if t is any NSViewControllerRepresentable.Type { r.append("NSViewControllerRepresentable") }
    if let c = t as? AnyClass {
        for p in ["NSCoding", "NSSecureCoding", "NSCopying"] where class_conformsToProtocol(c, NSProtocolFromString(p)!) { r.append(p) }
    }
    return r.joined(separator: ",")
}
for n in ["SidebarItem", "SidebarSection", "NavigationToken", "SettingsNavigationPath", "SettingsSearchItem",
          "TitlebarConfiguration", "InitializationParameters", "AEDescCodable", "Log", "SettingsExtension",
          "SettingsService", "SettingsExtensionHostViewController"] {
    guard let t = _typeByName(named("C", n)), let c = t as? AnyClass else { print("class", n, "FAIL not found"); continue }
    var chain: [String] = []
    var s: AnyClass? = class_getSuperclass(c)
    while let k = s {
        let guess = ["NSObject", "NSViewController", "NSResponder", "_TtCs12_SwiftObject", "Swift._SwiftObject"].first { NSStringFromClass(k) == $0 }
        chain.append(guess ?? "not guessed")
        s = class_getSuperclass(k)
    }
    let name = NSStringFromClass(c)
    print("class", n, "super", chain, "name dotted", name == "Settings.\(n)", "tt", name == "_TtC8Settings\(n.utf8.count)\(n)",
          "instance size", class_getInstanceSize(c), "conforms", conformances(t))
}
for n in ["SettingsExtensionHostView", "SettingsExtensionAccessoryView"] {
    guard let t = _typeByName(named("V", n)) else { print("struct", n, "FAIL not found"); continue }
    print("struct", n, "size", _openExistential(t, do: size), "conforms", conformances(t))
}

func plain(_ s: String) -> String { s.count < 80 && !s.contains(" ") ? s : "length \(s.count)" }
func describe<T>(_: T.Type, _ tag: UInt32) -> String {
    let meta = unsafeBitCast(T.self as Any.Type, to: UnsafeRawPointer.self)
    let table = meta.load(fromByteOffset: -8, as: UnsafeRawPointer.self)
    typealias Inject = @convention(c) (UnsafeMutableRawPointer, UInt32, UnsafeRawPointer) -> Void
    let inject = unsafeBitCast(table.load(fromByteOffset: 104, as: UnsafeRawPointer.self), to: Inject.self)
    let p = UnsafeMutablePointer<T>.allocate(capacity: 1)
    memset(UnsafeMutableRawPointer(p), 0, MemoryLayout<T>.size)
    inject(UnsafeMutableRawPointer(p), tag, meta)
    let v = p.move()
    var r = "tag \(tag)"
    if let text = v as? any CustomStringConvertible, "\(T.self)" == "SettingsAttributes" { r += " description " + plain(text.description) }
    if let raw = v as? any RawRepresentable { r += " raw " + plain("\(raw.rawValue)") + " rawType \(type(of: raw.rawValue))" }
    return r
}
let words = ["available", "unavailable", "unknown", "notAvailable", "hidden", "disabled", "enabled", "supported",
             "unsupported", "notSupported", "notApplicable", "undetermined", "error"]
func raws<T: RawRepresentable>(_: T.Type) {
    print("AvailabilityType RawValue", T.RawValue.self)
    for n in -3...12 {
        guard let raw = n as? T.RawValue, let v = T(rawValue: raw) else { continue }
        let text = (v as? any CustomStringConvertible)?.description ?? ""
        let same = words.first { $0 == text.lowercased().replacingOccurrences(of: " ", with: "") || $0.lowercased() == text.lowercased() }
        print("AvailabilityType raw", n, "description length", text.count, "equals", same ?? "no guess", "exactly", words.contains(text),
              "capitalized", words.map(\.capitalized).contains(text), "reflects", words.first { "\(Mirror(reflecting: v).subjectType).\($0)" == String(reflecting: v).split(separator: ".").suffix(2).joined(separator: ".") } ?? "-")
    }
}
nonisolated(unsafe) var currentTag: UInt32 = 0
func describeCurrent<T>(_ type: T.Type) -> String { describe(type, currentTag) }
func enumeration(_ label: String, _ mangled: String, _ cases: [String]) {
    guard let t = _typeByName(mangled) else { print("enum", label, "FAIL not found"); return }
    let meta = unsafeBitCast(t, to: UnsafeRawPointer.self)
    let table = meta.load(fromByteOffset: -8, as: UnsafeRawPointer.self)
    let bytes = table.load(fromByteOffset: 64, as: Int.self)
    let spare = table.load(fromByteOffset: 84, as: UInt32.self)
    print("enum", label, "size", bytes, "extra inhabitants", spare, "conforms", conformances(t))
    let count = bytes == 1 && spare > 200 ? 256 - Int(spare) : 0
    for tag in 0..<min(count, 16) {
        currentTag = UInt32(tag)
        print("enum", label, _openExistential(t, do: describeCurrent))
    }
    for c in cases {
        let line = (try? String(contentsOfFile: "probe/names.txt", encoding: .utf8))?.split(separator: "\n")
            .first { $0.contains("\(c.utf8.count)\(c)yA2") && $0.hasSuffix("FWC") }
        let found = line.flatMap { symbol(String($0.dropFirst())) }
        print("enum", label, "case", c, found.map { "tag \($0.load(as: UInt32.self))" } ?? "no such symbol")
    }
}
enumeration("SettingsAttributes", "8Settings17SettingsExtensionC18SettingsAttributesO",
            ["urlSchemes", "hasPersonalities", "searchTermsFileName", "providesSidebarItems", "providesAvailabilityCheck",
             "allowsXAppleSystemPreferencesURLScheme"])
enumeration("AvailabilityType", "8Settings16AvailabilityTypeO", [])
if let t = _typeByName("8Settings16AvailabilityTypeO") as? any RawRepresentable.Type { raws(t) }
if let p = objc_getProtocol("_EXExtensionRepresenting") {
    for n in ["_EXExtensionIdentity", "NSExtension", "_EXExtensionProcess", "_EXExtension"] {
        if let c = NSClassFromString(n) { print("representing:", n, class_conformsToProtocol(c, p)) }
    }
} else { print("no protocol _EXExtensionRepresenting") }
