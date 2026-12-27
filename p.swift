// Tolerance of coordinates and one key of the encoded form of PlaceDescriptor. Prints yes, no and numbers only.
import CoreLocation
import Foundation
import GeoToolbox
typealias P = PlaceDescriptor
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
@main struct M { static func main() {
    func c(_ x: Double, _ y: Double) -> P.PlaceRepresentation { .coordinate(.init(latitude: x, longitude: y)) }
    for f in [0.5, 0.72, 0.9, 0.99, 0.999999] { let e = f * 1e-6; print("off by \(f) millionths: latitude \(c(0, 0) == c(e, 0)) longitude \(c(0, 0) == c(0, e)) both \(c(0, 0) == c(e, e)) opposite \(c(0, 0) == c(e, -e)) negative \(c(0, 0) == c(-e, -e))") }
    print("exactly one millionth: latitude \(c(0, 0) == c(1e-6, 0)) longitude \(c(0, 0) == c(0, 1e-6)) next above \(c(0, 0) == c((1e-6).nextUp, 0)) next below \(c(0, 0) == c((1e-6).nextDown, 0))")
    b("not a number equals itself", c(.nan, 0) == c(.nan, 0)); b("infinity equals itself", c(.infinity, 0) == c(.infinity, 0))
    let d = P(representations: [.address("q")], commonName: "n"), o = ((try? JSONEncoder().encode(d)).flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]) ?? [:]
    var guesses: [String] = []
    for p in ["internal", "extended", "external", "fallback", "reserved", "unparsed", "optional", "hidden", "private", "unknown", "original", "archived", "provider", "resolved", "personal", "critical", "metadata", "features"] { guesses += [p + "SupportingRepresentations", p + "SupportingPlaceRepresentations", p + "PlaceRepresentations", p + "Representations"] }
    guesses += ["supportingInternalRepresentations", "supportingPrivateRepresentations", "supportingRepresentationsInternal", "_internalSupportingRepresentations", "supportingPlaceRepresentations", "additionalPlaceRepresentations", "unsupportedPlaceRepresentations", "internalPlaceRepresentations", "privateSupportingRepresentations", "_privateSupportingRepresentations"]
    var hit = false; for g in guesses where o[g] != nil && g.count == 33 { hit = true; print("the key is our guess \(g)") }; b("any guess right", hit)
    print("PASS end") } }
