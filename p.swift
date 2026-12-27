// Handle and Handle.Kind of LiveCommunicationKit. Prints numbers and yes or no only.
import Foundation
import LiveCommunicationKit
typealias H = Handle
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
func keys<T: Encodable>(_ v: T) -> Any? { (try? JSONEncoder().encode([v])).flatMap { (try? JSONSerialization.jsonObject(with: $0)) as? [Any] }?.first }
@main struct P { static func main() {
    let kinds: [(String, H.Kind)] = [("generic", .generic), ("phoneNumber", .phoneNumber), ("emailAddress", .emailAddress)]
    for (n, k) in kinds {
        let r: Any = k.rawValue
        if let i = r as? any FixedWidthInteger { print("\(n) raw is \(type(of: i)) \(i)") } else if let s = r as? String { b("\(n) raw is a String equal to the case name", s == n) } else { print("\(n) raw is something else") }
        let e = keys(k); b("\(n) encodes as a number", e is NSNumber); b("\(n) encodes as a string equal to the case name", (e as? String) == n); b("\(n) encodes as a dictionary with the case name", (e as? [String: Any])?[n] != nil)
    }
    let a = H(type: .phoneNumber, value: "zz1", displayName: "qq"), n = H(type: .phoneNumber, value: "zz1"), e = H(type: .phoneNumber, value: "zz1", displayName: "")
    b("displayName given is kept", a.displayName == "qq"); b("displayName nil gives the value", n.displayName == "zz1"); print("displayName nil has length \(n.displayName.count)"); b("displayName empty stays empty", e.displayName.isEmpty)
    var m = n; m.value = "other"; b("displayName follows a new value when nil", m.displayName == "other"); print("then its length is \(m.displayName.count)")
    b("equal although the display names differ", a == n); b("nil equals the value as display name", n == H(type: .phoneNumber, value: "zz1", displayName: "zz1")); b("equal although the types differ", n == H(type: .generic, value: "zz1")); b("equal although the values differ", n == H(type: .phoneNumber, value: "zz2"))
    b("equal hash when the display names differ", a.hashValue == n.hashValue)
    for (x, h) in [("with a display name", a), ("without", n)] {
        let d = keys(h) as? [String: Any] ?? [:]; print("\(x): \(d.count) encoded keys")
        for k in ["type", "value", "displayName", "kind", "_displayName"] { b("  key \(k)", d[k] != nil) }
        b("  value is stored as given", (d["value"] as? String) == "zz1")
        b("  decodes to an equal handle", (try? JSONDecoder().decode(H.self, from: JSONEncoder().encode(h))) == h)
    }
    for j in ["{\"type\":1,\"value\":\"v\"}", "{\"type\":1,\"value\":\"v\",\"displayName\":\"d\"}", "{\"value\":\"v\",\"displayName\":\"d\"}", "{\"type\":99,\"value\":\"v\",\"displayName\":\"d\"}"] { b("decodes own text of \(j.count) characters", (try? JSONDecoder().decode(H.self, from: Data(j.utf8))) != nil) }
    print("size of Handle \(MemoryLayout<H>.size), of Kind \(MemoryLayout<H.Kind>.size)"); b("Kind is CaseIterable", H.Kind.generic is any CaseIterable); b("Handle is CustomStringConvertible", (a as Any) is CustomStringConvertible)
    print("PASS end") } }
