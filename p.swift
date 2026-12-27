// MKMapItemRequest made from a PlaceDescriptor. Prints numbers and yes or no only; every text is our own.
import CoreLocation
import Foundation
import GeoToolbox
import MapKit
func b(_ n: String, _ v: Bool) { print("\(n): \(v ? "yes" : "no")") }
@main struct M { @MainActor static func main() async {
    let c = CLLocationCoordinate2D(latitude: 10.5, longitude: 20.25), l = CLLocation(latitude: 1, longitude: 2)
    let cases: [(String, PlaceDescriptor)] = [
        ("coordinate and name", .init(representations: [.coordinate(c)], commonName: "zz name")),
        ("coordinate only", .init(representations: [.coordinate(c)], commonName: nil)),
        ("coordinate and address", .init(representations: [.coordinate(c), .address("zz street 1, zz town")], commonName: "zz name")),
        ("device location", .init(representations: [.deviceLocation(l)], commonName: "zz name")),
        ("address without meaning", .init(representations: [.address("zzqqxx 99999 zzqqxx")], commonName: nil)),
        ("empty", .init(representations: [], commonName: nil)),
        ("invalid coordinate", .init(representations: [.coordinate(.init(latitude: 190, longitude: -190))], commonName: "zz name"))]
    for (n, d) in cases {
        let r = MKMapItemRequest(placeDescriptor: d); print("-- \(n)"); b("descriptor is kept", r.placeDescriptor == d); b("identifier is nil", r.mapItemIdentifier == nil); b("loading before", r.isLoading); b("cancelled before", r.isCancelled)
        let done = await withTaskGroup(of: String.self) { g -> String in
            g.addTask { @MainActor in
                await withCheckedContinuation { k in var once = false
                    r.getMapItem { i, e in if once { return }; once = true
                        var s = "item \(i == nil ? "no" : "yes"), error \(e == nil ? "no" : "yes")"
                        if let e = e as NSError? { s += ", MKErrorDomain \(e.domain == MKErrorDomain ? "yes" : "no"), code \(e.code)" }
                        if let i { let p = i.location.coordinate; s += ", same coordinate \(p.latitude == (d.coordinate?.latitude ?? 999) && p.longitude == (d.coordinate?.longitude ?? 999) ? "yes" : "no, near \(abs(p.latitude - (d.coordinate?.latitude ?? 999)) < 0.01)"), name ours \(i.name == "zz name"), name nil \(i.name == nil), name length \(i.name?.count ?? -1), identifier nil \(i.identifier == nil), address nil \(i.address == nil), current location \(i.isCurrentLocation)" }
                        k.resume(returning: s + ", main thread \(Thread.isMainThread)") }
                    b("loading after the start", r.isLoading) } }
            g.addTask { try? await Task.sleep(nanoseconds: 9_000_000_000); return "no answer in 9 s" }
            let x = await g.next()!; g.cancelAll(); return x == "no answer in 9 s" ? x : x }
        print(done); b("loading at the end", r.isLoading) }
    let i = MKMapItemRequest(mapItemIdentifier: MKMapItem.Identifier(rawValue: "I0123456789ABCDEF")!); b("descriptor of an identifier request is nil", i.placeDescriptor == nil)
    print("PASS end"); exit(0) } }
