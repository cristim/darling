// PlaceDescriptor of GeoToolbox. Prints numbers and yes or no only; every text is our own.
import CoreLocation
import Foundation
import GeoToolbox
typealias P = PlaceDescriptor
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
func json<T: Encodable>(_ v: T) -> Any? { (try? JSONEncoder().encode([v])).flatMap { (try? JSONSerialization.jsonObject(with: $0)) as? [Any] }?.first }
let guesses = ["representations", "commonName", "supportingRepresentations", "address", "coordinate", "deviceLocation", "serviceIdentifiers", "_0", "latitude", "longitude", "altitude", "horizontalAccuracy", "verticalAccuracy", "timestamp", "course", "speed", "courseAccuracy", "speedAccuracy", "floor", "location", "type", "value", "identifiers", "ellipsoidalAltitude"]
func shape(_ n: String, _ v: Any?, _ depth: Int = 0) {
    let i = String(repeating: "  ", count: depth)
    switch v {
    case let d as [String: Any]:
        let known = guesses.filter { d[$0] != nil }; print("\(i)\(n): dictionary, \(d.count) keys, \(d.count - known.count) not guessed"); for k in known { shape(k, d[k], depth + 1) }
    case let a as [Any]: print("\(i)\(n): array of \(a.count)"); for (j, e) in a.enumerated() where j < 4 { shape("[\(j)]", e, depth + 1) }
    case let s as String: print("\(i)\(n): string, ours: \(["zz street", "zz name", "zz.id", "zz.two", "1", "2"].contains(s) ? "yes" : "no, length \(s.count)")")
    case let x as NSNumber: print("\(i)\(n): number \(x)")
    case is NSNull: print("\(i)\(n): null")
    default: print("\(i)\(n): nothing") }
}
@main struct M { static func main() {
    let c1 = CLLocationCoordinate2D(latitude: 10.5, longitude: 20.25), c2 = CLLocationCoordinate2D(latitude: 1, longitude: 2)
    func loc(_ t: Double) -> CLLocation { CLLocation(coordinate: c2, altitude: 3, horizontalAccuracy: 4, verticalAccuracy: 5, course: 6, speed: 7, timestamp: Date(timeIntervalSinceReferenceDate: t)) }
    if CommandLine.arguments.count > 1 {
        switch CommandLine.arguments[1] { case "0": print("empty list gives \(P(representations: [], commonName: nil).representations.count)"); case "1": print("empty address gives \(P(representations: [.address("")], commonName: nil).representations.count)"); default: print("bad coordinate gives \(P(representations: [.coordinate(CLLocationCoordinate2D(latitude: 190, longitude: -190))], commonName: nil).representations.count)") }
        return }
    func s(_ c: CLLocationCoordinate2D?) -> String { c.map { "\($0.latitude) \($0.longitude)" } ?? "nil" }
    let a = P(representations: [.address("zz street"), .coordinate(c1), .address("zz two"), .coordinate(c2)], commonName: "zz name")
    b("address is the first one", a.address == "zz street"); print("coordinate \(s(a.coordinate))"); print("representations \(a.representations.count) supporting \(a.supportingRepresentations.count)"); b("commonName", a.commonName == "zz name")
    let d = P(representations: [.deviceLocation(loc(0))], commonName: nil); print("coordinate of only a device location: \(s(d.coordinate))"); b("address nil", d.address == nil); b("commonName nil", d.commonName == nil)
    let dc = P(representations: [.deviceLocation(loc(0)), .coordinate(c1)], commonName: nil); print("coordinate with a device location first: \(s(dc.coordinate))")
    b("empty common name stays", P(representations: [.address("q")], commonName: "").commonName == "")
    let sv = P(representations: [.address("q")], commonName: nil, supportingRepresentations: [.serviceIdentifiers(["zz.id": "1"]), .serviceIdentifiers(["zz.id": "2", "zz.two": "2"])])
    b("service identifier: first wins", sv.serviceIdentifier(for: "zz.id") == "1"); b("second list is searched", sv.serviceIdentifier(for: "zz.two") == "2"); b("unknown is nil", sv.serviceIdentifier(for: "nope") == nil); b("case differs is nil", sv.serviceIdentifier(for: "ZZ.ID") == nil)
    func eq(_ n: String, _ x: P.PlaceRepresentation, _ y: P.PlaceRepresentation) { b("equal, \(n)", x == y) }
    eq("same address", .address("q"), .address("q")); eq("other case of letters", .address("q"), .address("Q")); eq("same coordinate", .coordinate(c1), .coordinate(c1)); eq("coordinate off by 1e-12", .coordinate(c1), .coordinate(.init(latitude: 10.5 + 1e-12, longitude: 20.25))); eq("coordinate off by 1e-7", .coordinate(c1), .coordinate(.init(latitude: 10.5 + 1e-7, longitude: 20.25)))
    let l = loc(0); eq("same location object", .deviceLocation(l), .deviceLocation(l)); eq("location with the same values", .deviceLocation(l), .deviceLocation(loc(0))); eq("location at another time", .deviceLocation(l), .deviceLocation(loc(9))); eq("coordinate and location", .coordinate(c2), .deviceLocation(l))
    let q = P(representations: [.address("q")], commonName: nil); b("descriptors equal", q == P(representations: [.address("q")], commonName: nil)); b("equal with another name", q == P(representations: [.address("q")], commonName: "n")); b("equal with other supporting ones", q == P(representations: [.address("q")], commonName: nil, supportingRepresentations: [.serviceIdentifiers(["a": "b"])])); b("equal in another order", P(representations: [.address("q"), .address("r")], commonName: nil) == P(representations: [.address("r"), .address("q")], commonName: nil))
    shape("address", json(P.PlaceRepresentation.address("zz street"))); shape("coordinate", json(P.PlaceRepresentation.coordinate(c1))); shape("deviceLocation", json(P.PlaceRepresentation.deviceLocation(loc(100)))); shape("serviceIdentifiers", json(P.SupportingPlaceRepresentation.serviceIdentifiers(["type": "zz.id"]))); shape("descriptor", json(a)); shape("descriptor without a name", json(sv))
    for (n, x) in [("address and coordinate", a), ("device location", d), ("services", sv)] { let r = try? JSONDecoder().decode(P.self, from: JSONEncoder().encode(x)); b("\(n) decodes", r != nil); b("\(n) decodes equal", r == x); if case .deviceLocation(let m)? = r?.representations.first { print("  altitude \(m.altitude) accuracy \(m.horizontalAccuracy) \(m.verticalAccuracy) course \(m.course) speed \(m.speed) time \(m.timestamp.timeIntervalSinceReferenceDate)") } }
    print("description lengths \(q.description.count) \(a.description.count) \(d.description.count) \(P(representations: [.address("qqqq")], commonName: nil).description.count) \(P(representations: [.address("q")], commonName: "nnnn").description.count)"); b("description has the address", a.description.contains("zz street")); b("description has the name", a.description.contains("zz name")); b("description is the name", a.description == "zz name"); b("description of one address is the address", q.description == "q")
    b("Hashable", (a as Any) is any Hashable); b("representation Hashable", (P.PlaceRepresentation.address("q") as Any) is any Hashable)
    print("PASS end") } }
