import AppIntents
import CoreLocation
import Foundation
import GeoToolbox
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
@main struct M { static func main() {
    typealias P = PlaceDescriptor
    b("ValueType is itself", P.ValueType.self == P.self); b("UnwrappedType is itself", P.UnwrappedType.self == P.self)
    print("resolvers \(Array(P.defaultResolverSpecification).count)"); b("empty resolver list type", type(of: P.defaultResolverSpecification) == EmptyResolverSpecification<P>.self)
    b("identifier is the type name", P.persistentIdentifier == "PlaceDescriptor"); print("identifier length \(P.persistentIdentifier.count)")
    let t = P.typeDisplayRepresentation; let n = String(localized: t.name); print("type name length \(n.count)"); b("type name is Place", n == "Place")
    let c = CLLocationCoordinate2D(latitude: 10.5, longitude: 20.25)
    for (l, p) in [("name and address", P(representations: [.address("zz street"), .coordinate(c)], commonName: "zz name")), ("address", P(representations: [.address("zz street")], commonName: nil)), ("coordinate", P(representations: [.coordinate(c)], commonName: nil)), ("empty name", P(representations: [.address("zz street")], commonName: ""))] {
        let d = p.displayRepresentation, title = String(localized: d.title), sub = d.subtitle.map { String(localized: $0) }, s = String(localized: p.localizedStringResource)
        print("\(l): title length \(title.count) name \(title == "zz name") address \(title == "zz street"), subtitle length \(sub?.count ?? -1) name \(sub == "zz name") address \(sub == "zz street"), image \(d.image != nil), resource equals title \(s == title)") }
    print("PASS end") } }
