/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// Shows SwiftUI maps in windows and reads the public properties of the MKMapView inside.
import AppKit
import MapKit
import SwiftUI
import _MapKit_SwiftUI

var failures = 0
@MainActor func check(_ ok: Bool, _ what: String = "", line: Int = #line) {
	guard !ok else { return }
	print("FAIL line \(line) \(what)")
	failures += 1
}

func find(_ view: NSView) -> MKMapView? { (view as? MKMapView) ?? view.subviews.lazy.compactMap(find).first }
func near(_ a: Double, _ b: Double, _ tolerance: Double) -> Bool { abs(a - b) <= tolerance }
func isRegion(_ map: MKMapView, _ latitude: Double, _ longitude: Double, _ high: Double, _ tolerance: Double = 0.02) -> Bool {
	let region = map.region
	return near(region.center.latitude, latitude, tolerance) && near(region.center.longitude, longitude, tolerance) && near(region.span.latitudeDelta, high, tolerance)
}

let one = CLLocationCoordinate2D(latitude: 10, longitude: 20), two = CLLocationCoordinate2D(latitude: 11, longitude: 21)
let area = MKCoordinateRegion(center: one, span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2))
var windows: [NSWindow] = []

@MainActor func settle(_ seconds: Double = 1) async { try? await Task.sleep(nanoseconds: UInt64(seconds * 1e9)) }

@MainActor func open(_ view: some View) -> NSWindow {
	let window = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
	window.isReleasedWhenClosed = false
	window.contentView = NSHostingView(rootView: view.frame(width: 400, height: 300))
	window.orderFrontRegardless()
	windows.append(window)
	return window
}

/// Opens all of the maps at once, then checks each of them.
@MainActor struct Cases {
	private var all: [(String, NSWindow, (MKMapView) -> Bool)] = []
	mutating func add(_ name: String, _ view: some View, _ test: @escaping (MKMapView) -> Bool) { all.append((name, open(view), test)) }
	func run() async {
		await settle(3)
		for (name, window, test) in all {
			if let map = find(window.contentView!) { check(test(map), name) } else { check(false, name + ": no map view") }
		}
	}
}

@MainActor func styles() async {
	var cases = Cases()
	func standard(_ map: MKMapView) -> MKStandardMapConfiguration? { map.preferredConfiguration as? MKStandardMapConfiguration }
	func hybrid(_ map: MKMapView) -> MKHybridMapConfiguration? { map.preferredConfiguration as? MKHybridMapConfiguration }
	cases.add("plain", Map()) { map in
		guard let style = standard(map) else { return false }
		return style.elevationStyle == .flat && style.emphasisStyle == .default && !style.showsTraffic && style.pointOfInterestFilter?.includes(.bank) == true
			&& map.showsCompass && !map.showsScale && !map.showsZoomControls && !map.showsUserLocation && map.delegate != nil
	}
	cases.add("standard", Map().mapStyle(.standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .including([.cafe]), showsTraffic: true))) { map in
		guard let style = standard(map), let filter = style.pointOfInterestFilter else { return false }
		return style.elevationStyle == .realistic && style.emphasisStyle == .muted && style.showsTraffic && filter.includes(.cafe) && !filter.includes(.bank)
	}
	cases.add("excluding", Map().mapStyle(.standard(pointsOfInterest: .excluding([.cafe])))) { map in
		guard let filter = standard(map)?.pointOfInterestFilter else { return false }
		return !filter.includes(.cafe) && filter.includes(.bank)
	}
	cases.add("hybrid", Map().mapStyle(.hybrid(elevation: .realistic, pointsOfInterest: .excludingAll, showsTraffic: true))) { map in
		guard let style = hybrid(map) else { return false }
		return style.elevationStyle == .realistic && style.showsTraffic && style.pointOfInterestFilter?.includes(.bank) == false
	}
	cases.add("imagery", Map().mapStyle(.imagery)) { $0.preferredConfiguration is MKImageryMapConfiguration }
	cases.add("innermost style", Map().mapStyle(.imagery).mapStyle(.hybrid)) { $0.preferredConfiguration is MKImageryMapConfiguration }
	cases.add("style of a container", VStack { Map() }.mapStyle(.hybrid)) { hybrid($0) != nil }
	await cases.run()
}

@MainActor func settings() async {
	var cases = Cases()
	check(MapInteractionModes.pan.rawValue == 1 && MapInteractionModes.zoom.rawValue == 2 && MapInteractionModes.rotate.rawValue == 4)
	check(MapInteractionModes.pitch.rawValue == 8 && MapInteractionModes.all.rawValue == 15)
	cases.add("no modes", Map(interactionModes: [])) { !$0.isScrollEnabled && !$0.isZoomEnabled && !$0.isRotateEnabled && !$0.isPitchEnabled }
	cases.add("pan and pitch", Map(interactionModes: [.pan, .pitch])) { $0.isScrollEnabled && !$0.isZoomEnabled && !$0.isRotateEnabled && $0.isPitchEnabled }
	cases.add("distances", Map(bounds: MapCameraBounds(minimumDistance: 1000, maximumDistance: 50000))) {
		$0.cameraZoomRange.minCenterCoordinateDistance == 1000 && $0.cameraZoomRange.maxCenterCoordinateDistance == 50000
	}
	cases.add("boundary", Map(bounds: MapCameraBounds(centerCoordinateBounds: area))) {
		guard let region = $0.cameraBoundary?.region else { return false }
		return near(region.center.latitude, 10, 0.01) && near(region.span.longitudeDelta, 2, 0.01)
	}
	cases.add("region", Map(initialPosition: .region(area))) { isRegion($0, 10, 20, 2) }
	cases.add("camera", Map(initialPosition: .camera(MapCamera(centerCoordinate: one, distance: 5000, heading: 90, pitch: 30)))) {
		let camera = $0.camera
		return near(camera.centerCoordinate.latitude, 10, 0.001) && near(camera.centerCoordinateDistance, 5000, 5) && near(camera.heading, 90, 0.01) && near(camera.pitch, 30, 0.01)
	}
	await cases.run()

	check(MapCameraPosition.automatic == .automatic && MapCameraPosition.automatic.region == nil)
	let user = MapCameraPosition.userLocation(followsHeading: true, fallback: .region(area))
	check(user.followsUserLocation && user.followsUserHeading && user.fallbackPosition?.region != nil && user.region == nil)
	check(MapCameraPosition.region(area) == .region(area) && MapCameraPosition.region(area) != .automatic)
}

@MainActor func content() async {
	var cases = Cases()
	cases.add("framing", Map { Marker("abc", coordinate: one); Marker("abcd", systemImage: "star", coordinate: two).tint(.green) }) { map in
		let marks = map.annotations.sorted { $0.coordinate.latitude < $1.coordinate.latitude }
		guard marks.count == 2, let first = map.view(for: marks[0]) as? MKMarkerAnnotationView, let second = map.view(for: marks[1]) as? MKMarkerAnnotationView else { return false }
		return isRegion(map, 10.5652, 20.5, 1.3886, 0.03) && marks[1].title == "abcd" && first.markerTintColor == nil && second.markerTintColor != nil
			&& second.glyphImage != nil && !first.isEnabled
	}
	cases.add("one marker", Map { Marker("abc", coordinate: one) }) { isRegion($0, 10, 20, 0.0002, 0.0001) }
	cases.add("views", Map { Marker("abc", monogram: Text("xy"), coordinate: one).annotationTitles(.hidden); Annotation("abcde", coordinate: two) { Color.red.frame(width: 20, height: 20) } }) { map in
		let marks = map.annotations.sorted { $0.coordinate.latitude < $1.coordinate.latitude }
		guard marks.count == 2, let marker = map.view(for: marks[0]) as? MKMarkerAnnotationView, let view = map.view(for: marks[1]) else { return false }
		return marker.titleVisibility == .hidden && marker.glyphText == "xy" && !(view is MKMarkerAnnotationView) && view.isEnabled
	}
	cases.add("selection", Map(selection: .constant(Optional(1))) { Marker("abc", coordinate: one).tag(1); Marker("abc", coordinate: two).tag(2) }) { map in
		map.selectedAnnotations.count == 1 && map.selectedAnnotations[0].coordinate.latitude == 10 && map.view(for: map.selectedAnnotations[0])?.isEnabled == true
	}
	cases.add("shapes", Map { MapPolyline(coordinates: [one, two]).stroke(.red, lineWidth: 3); MapCircle(center: one, radius: 5000).foregroundStyle(.blue) }) { map in
		guard map.overlays.count == 2, let line = map.renderer(for: map.overlays[0]) as? MKPolylineRenderer else { return false }
		return map.overlays[1] is MKCircle && line.lineWidth == 3 && isRegion(map, 10.5456, 20.477, 1.4513, 0.03)
	}
	await cases.run()
}

@MainActor final class Model: ObservableObject {
	@Published var isHybrid = false
	@Published var count = 1
	@Published var position = MapCameraPosition.region(area)
	@Published var tag: Int?
	var cameras = 0
}

struct Live: View {
	@ObservedObject var model: Model
	var body: some View {
		Map(position: $model.position, selection: $model.tag) {
			ForEach(0 ..< model.count, id: \.self) { i in Marker("abc", coordinate: .init(latitude: 10 + Double(i) / 4, longitude: 20)).tag(i) }
		}
		.mapStyle(model.isHybrid ? .hybrid : .standard)
		.onMapCameraChange { _ in model.cameras += 1 }
	}
}

@MainActor func changes() async {
	let model = Model(), window = open(Live(model: model))
	await settle(2)
	guard let map = find(window.contentView!), let first = map.annotations.first else { return check(false, "no map or marker") }
	model.isHybrid = true
	model.count = 3
	model.position = .region(MKCoordinateRegion(center: two, span: area.span))
	await settle()
	check(map.preferredConfiguration is MKHybridMapConfiguration && map.annotations.count == 3 && map.annotations.contains { $0 === first })
	check(isRegion(map, 11, 21, 2) && !model.position.positionedByUser && model.cameras > 0)
	model.tag = 1
	await settle()
	check(map.selectedAnnotations.first?.coordinate.latitude == 10.25)
	map.selectAnnotation(map.annotations.first { $0.coordinate.latitude == 10.5 }!, animated: false)
	await settle()
	check(model.tag == 2)
	map.deselectAnnotation(map.selectedAnnotations[0], animated: false)
	await settle()
	check(model.tag == nil)
}

NSApplication.shared.setActivationPolicy(.accessory)
Task { @MainActor in
	await styles()
	await settings()
	await content()
	await changes()
	print(failures == 0 ? "PASS" : "\(failures) failures")
	exit(failures == 0 ? 0 : 1)
}
NSApplication.shared.run()
