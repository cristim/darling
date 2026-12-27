// Typecheck of which CoreLocation properties are optional in Swift. A property that the headers do not
// annotate is imported as T!, which none of the exact types below accepts through a key path.
// Build: swiftc -typecheck corelocation_nullability.swift -target x86_64-apple-macosx26.0 -sdk <SDK>

import CoreLocation
import Foundation

let timestamp: KeyPath<CLLocation, Date> = \.timestamp
let floor: KeyPath<CLLocation, CLFloor?> = \.floor
let source: KeyPath<CLLocation, CLLocationSourceInformation?> = \.sourceInformation
let identifier: KeyPath<CLRegion, String> = \.identifier
let location: KeyPath<CLLocationManager, CLLocation?> = \.location
let delegate: KeyPath<CLLocationManager, CLLocationManagerDelegate?> = \.delegate

func make(_ center: CLLocationCoordinate2D) -> (CLLocation, CLCircularRegion) {
    (CLLocation(latitude: center.latitude, longitude: center.longitude),
        CLCircularRegion(center: center, radius: 1, identifier: "region"))
}

final class Delegate: NSObject, CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {}
    func locationManager(_ manager: CLLocationManager, didUpdateTo newLocation: CLLocation, from oldLocation: CLLocation) {}
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {}
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {}
}
