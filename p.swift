// Encoded form and coordinate tolerance of PlaceDescriptor. Prints numbers and yes or no only.
import CoreLocation
import Foundation
import GeoToolbox
typealias P = PlaceDescriptor
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
func dict(_ p: P) -> [String: Any] { ((try? JSONEncoder().encode(p)).flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]) ?? [:] }
func dec(_ d: [String: Any]) -> P? { (try? JSONSerialization.data(withJSONObject: d)).flatMap { try? JSONDecoder().decode(P.self, from: $0) } }
@main struct M { static func main() {
    func c(_ x: Double, _ y: Double) -> P.PlaceRepresentation { .coordinate(.init(latitude: x, longitude: y)) }
    for e in [1e-6, 2e-6, 5e-6, 9e-6, 1.1e-5, 2e-5, 5e-5, 9e-5, 1.1e-4, 2e-4, 5e-4, 9e-4, 1.1e-3, 1e-2] { print("off by \(e): latitude \(c(10, 20) == c(10 + e, 20)) longitude \(c(10, 20) == c(10, 20 + e)) both \(c(10, 20) == c(10 + e, 20 + e)) at latitude 80 \(c(80, 20) == c(80, 20 + e))") }
    b("longitude 180 and -180", c(0, 180) == c(0, -180))
    let l = CLLocation(coordinate: .init(latitude: 1, longitude: 2), altitude: 3, horizontalAccuracy: 4, verticalAccuracy: 5, course: 6, speed: 7, timestamp: Date(timeIntervalSinceReferenceDate: 100))
    let d = P(representations: [.deviceLocation(l)], commonName: nil), s = ((dict(d)["representations"] as? [Any])?.first as? String) ?? ""
    if let raw = Data(base64Encoded: s) { print("base64 of \(raw.count) bytes")
        b("archive of a CLLocation", (try? NSKeyedUnarchiver.unarchivedObject(ofClass: CLLocation.self, from: raw)) != nil)
        b("same length as our secure archive", (try? NSKeyedArchiver.archivedData(withRootObject: l, requiringSecureCoding: true))?.count == raw.count)
        b("binary property list", raw.starts(with: Array("bplist".utf8))) } else { b("base64", false) }
    b("we can write one", dec(["representations": [((try? NSKeyedArchiver.archivedData(withRootObject: l, requiringSecureCoding: true)) ?? Data()).base64EncodedString()], "supportingRepresentations": []]) != nil)
    let a = P(representations: [.address("q")], commonName: "n"), o = dict(a), known: Set = ["representations", "commonName", "supportingRepresentations"]
    for k in o.keys where !known.contains(k) {
        print("extra key of length \(k.count)"); for g in ["id", "identifier", "uuid", "UUID", "version", "encodingVersion", "schemaVersion", "type", "mapItemIdentifier", "timestamp", "date", "source", "timeZone", "isCurrentLocation", "schema", "formatVersion", "codingVersion", "archiveVersion", "_version", "descriptorVersion"] where g == k { print("  it is our guess \(g)") }
        let v = o[k]!; if let n = v as? NSNumber { print("  number \(n)") } else if let t = v as? String { print("  string of length \(t.count)"); b("  is a UUID", UUID(uuidString: t) != nil) } else if let x = v as? [Any] { print("  array of \(x.count)") } else if let x = v as? [String: Any] { print("  dictionary of \(x.count)") } else { print("  something else") }
        b("  same value for an equal descriptor", (dict(P(representations: [.address("q")], commonName: "n"))[k] as? NSObject) == (v as? NSObject)); b("  same value for another one", (dict(d)[k] as? NSObject) == (v as? NSObject))
        var w = o; w[k] = nil; b("  decodes without it", dec(w) != nil); b("  and is equal", dec(w) == a)
        if v is NSNumber { for n in [0, 1, 2, 3, 99] { w[k] = n; b("  decodes with \(n)", dec(w) != nil) } } }
    for k in known { var w = o; w[k] = nil; b("decodes without \(k)", dec(w) != nil) }
    b("decodes an empty list", { var w = o; w["representations"] = [Any](); return dec(w) != nil }()); b("an address that is base64 stays an address", { let t = P(representations: [.address("zzzz")], commonName: nil); return dec(dict(t)) == t }())
    b("supporting ones may be an unknown case", { var w = o; w["supportingRepresentations"] = [["other": 1]]; return dec(w) != nil }())
    print("PASS end") } }
