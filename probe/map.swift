// How the SwiftUI Map sets up its MKMapView, read through the public properties of that view. Prints no text of the system.
import AppKit
import MapKit
import SwiftUI

func find(_ view: NSView) -> MKMapView? { (view as? MKMapView) ?? view.subviews.lazy.compactMap(find).first }
func n(_ v: Double) -> String { v > 1e15 ? "huge" : String(format: "%.4f", v) }
func config(_ c: MKMapConfiguration) -> String {
    let e = "elevation \(c.elevationStyle.rawValue)"
    func p(_ f: MKPointOfInterestFilter?) -> String {
        guard let f else { return "nil" }
        return "cafe \(f.includes(.cafe)) bank \(f.includes(.bank))"
    }
    if let c = c as? MKStandardMapConfiguration { return "standard \(e) emphasis \(c.emphasisStyle.rawValue) traffic \(c.showsTraffic) poi \(p(c.pointOfInterestFilter))" }
    if let c = c as? MKHybridMapConfiguration { return "hybrid \(e) traffic \(c.showsTraffic) poi \(p(c.pointOfInterestFilter))" }
    return c is MKImageryMapConfiguration ? "imagery \(e)" : "other \(e)"
}
func modes(_ m: MKMapView) -> String { "zoom \(m.isZoomEnabled) scroll \(m.isScrollEnabled) pitch \(m.isPitchEnabled) rotate \(m.isRotateEnabled)" }
func limits(_ m: MKMapView) -> String {
    let r = m.cameraZoomRange, b = m.cameraBoundary
    return "zoom min \(r.map { n($0.minCenterCoordinateDistance) } ?? "nil") max \(r.map { n($0.maxCenterCoordinateDistance) } ?? "nil") boundary \(b.map { "\(n($0.region.center.latitude)),\(n($0.region.center.longitude)) span \(n($0.region.span.latitudeDelta)),\(n($0.region.span.longitudeDelta))" } ?? "nil")"
}
func region(_ m: MKMapView) -> String { "\(n(m.region.center.latitude)),\(n(m.region.center.longitude)) span \(n(m.region.span.latitudeDelta)),\(n(m.region.span.longitudeDelta))" }
func len(_ s: String??) -> String { (s ?? nil).map { "\($0.count)" } ?? "nil" }
func marks(_ m: MKMapView) -> String {
    m.annotations.sorted { $0.coordinate.latitude < $1.coordinate.latitude }.map { a in
        let v = m.view(for: a), k = v as? MKMarkerAnnotationView
        return "(\(n(a.coordinate.latitude)) title \(len(a.title)) subtitle \(len(a.subtitle)) point \(a is MKPointAnnotation) view \(v != nil) marker \(k != nil) titles \(k?.titleVisibility.rawValue ?? -1) subtitles \(k?.subtitleVisibility.rawValue ?? -1) tint \(k?.markerTintColor != nil) glyph \(len(k?.glyphText)) image \(k?.glyphImage != nil) enabled \(v?.isEnabled ?? false) callout \(v?.canShowCallout ?? false))"
    }.joined(separator: " ")
}
let p1 = CLLocationCoordinate2D(latitude: 10, longitude: 20), p2 = CLLocationCoordinate2D(latitude: 11, longitude: 21)
let area = MKCoordinateRegion(center: p1, span: MKCoordinateSpan(latitudeDelta: 2, longitudeDelta: 2))

@MainActor func shown(_ name: String, seconds: Double = 3, _ view: some View, _ read: @escaping (MKMapView) -> String) async {
    let w = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
    w.isReleasedWhenClosed = false
    w.contentView = NSHostingView(rootView: view.frame(width: 400, height: 300)); w.orderFrontRegardless()
    try? await Task.sleep(for: .seconds(seconds))
    if let m = find(w.contentView!) { print("\(name): \(read(m))") } else { print("\(name): no map view") }
    fflush(stdout)
    // Kept open: another case may run beside it.
}
@Observable final class Model { var style = 0; var count = 1; var position = MapCameraPosition.region(area); var tag: Int?; var cameras = 0 }
struct Live: View {
    @Bindable var model: Model
    var body: some View {
        Map(position: $model.position, selection: $model.tag) {
            ForEach(0..<model.count, id: \.self) { i in Marker("abc", coordinate: .init(latitude: 10 + Double(i) / 4, longitude: 20)).tag(i) }
        }
        .mapStyle(model.style == 0 ? .standard : .hybrid)
        .onMapCameraChange { _ in model.cameras += 1 }
    }
}
@main struct Main {
    @MainActor static func main() async {
        NSApplication.shared.setActivationPolicy(.accessory)
        Task { await go() }
        NSApplication.shared.run()
    }
    @MainActor static func go() async {
        await withTaskGroup(of: Void.self) { g in
            func styled(_ name: String, _ s: MapStyle) { g.addTask { @MainActor in await shown("style " + name, Map().mapStyle(s)) { config($0.preferredConfiguration) } } }
            g.addTask { @MainActor in await shown("plain", Map()) { "\(config($0.preferredConfiguration)) | \(modes($0)) | \(limits($0)) | compass \($0.showsCompass) scale \($0.showsScale) zoomControls \($0.showsZoomControls) pitchControl \($0.showsPitchControl) user \($0.showsUserLocation) delegate \($0.delegate != nil)" } }
            styled("standard", .standard); styled("hybrid", .hybrid); styled("imagery", .imagery)
            styled("standard realistic muted cafe traffic", .standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .including([.cafe]), showsTraffic: true))
            styled("standard flat excluding cafe", .standard(elevation: .flat, pointsOfInterest: .excluding([.cafe])))
            styled("standard excludingAll", .standard(pointsOfInterest: .excludingAll)); styled("standard()", .standard())
            styled("hybrid realistic excludingAll traffic", .hybrid(elevation: .realistic, pointsOfInterest: .excludingAll, showsTraffic: true))
            styled("imagery realistic", .imagery(elevation: .realistic)); styled("imagery flat", .imagery(elevation: .flat))
            g.addTask { @MainActor in await shown("two styles, outer hybrid", Map().mapStyle(.imagery).mapStyle(.hybrid)) { config($0.preferredConfiguration) } }
            g.addTask { @MainActor in await shown("style on a container", VStack { Map() }.mapStyle(.hybrid)) { config($0.preferredConfiguration) } }
        }
        await withTaskGroup(of: Void.self) { g in
            for (name, m) in [("none", []), ("pan", .pan), ("zoom", .zoom), ("pitch", .pitch), ("rotate", .rotate), ("all", .all)] as [(String, MapInteractionModes)] {
                g.addTask { @MainActor in await shown("modes \(name) raw \(m.rawValue)", Map(interactionModes: m)) { modes($0) } }
            }
            g.addTask { @MainActor in await shown("bounds distances", Map(bounds: MapCameraBounds(minimumDistance: 1000, maximumDistance: 50000))) { limits($0) } }
            g.addTask { @MainActor in await shown("bounds minimum", Map(bounds: MapCameraBounds(minimumDistance: 1000))) { limits($0) } }
            g.addTask { @MainActor in await shown("bounds region", Map(bounds: MapCameraBounds(centerCoordinateBounds: area))) { limits($0) } }
            g.addTask { @MainActor in await shown("position region", Map(initialPosition: .region(area))) { region($0) } }
            g.addTask { @MainActor in await shown("position camera", Map(initialPosition: .camera(MapCamera(centerCoordinate: p1, distance: 5000, heading: 90, pitch: 30)))) { "\(n($0.camera.centerCoordinate.latitude)) distance \(n($0.camera.centerCoordinateDistance)) heading \(n($0.camera.heading)) pitch \(n($0.camera.pitch))" } }
            g.addTask { @MainActor in await shown("automatic, one marker", Map { Marker("abc", coordinate: p1) }) { "\(region($0)) | \(marks($0))" } }
            g.addTask { @MainActor in await shown("automatic, two markers", Map { Marker("abc", coordinate: p1); Marker("abcd", systemImage: "star", coordinate: p2).tint(.green) }) { "\(region($0)) | \(marks($0))" } }
            g.addTask { @MainActor in await shown("monogram, annotation", Map { Marker("abc", monogram: Text("xy"), coordinate: p1).annotationTitles(.hidden); Annotation("abcde", coordinate: p2) { Color.red.frame(width: 20, height: 20) } }) { marks($0) } }
            g.addTask { @MainActor in await shown("tagged marker", Map(selection: .constant(Optional(1))) { Marker("abc", coordinate: p1).tag(1); Marker("abc", coordinate: p2).tag(2) }) { "\(marks($0)) | selected \($0.selectedAnnotations.count)" } }
            g.addTask { @MainActor in await shown("overlays", Map { MapPolyline(coordinates: [p1, p2]).stroke(.red, lineWidth: 3); MapCircle(center: p1, radius: 5000).foregroundStyle(.blue) }) { m in "\(region(m)) | " + m.overlays.map { o in "polyline \(o is MKPolyline) circle \(o is MKCircle) line \((m.renderer(for: o) as? MKOverlayPathRenderer)?.lineWidth ?? -1)" }.joined(separator: "; ") } }
        }
        let model = Model()
        var map: MKMapView?
        await shown("live", Live(model: model)) { map = $0; return "\(config($0.preferredConfiguration)) annotations \($0.annotations.count) \(region($0))" }
        guard let map else { print("=== end"); exit(1) }
        let first = map.annotations.first
        model.style = 1; model.count = 3; model.position = .region(MKCoordinateRegion(center: p2, span: area.span))
        try? await Task.sleep(for: .seconds(2))
        print("live changed: \(config(map.preferredConfiguration)) annotations \(map.annotations.count) kept \(map.annotations.contains { $0 === first }) \(region(map)) byUser \(model.position.positionedByUser)")
        model.tag = 1; try? await Task.sleep(for: .seconds(1))
        print("live tag set: selected \(map.selectedAnnotations.map { n($0.coordinate.latitude) })")
        if let a = map.annotations.first(where: { $0.coordinate.latitude == 10.5 }) { map.selectAnnotation(a, animated: false) }
        try? await Task.sleep(for: .seconds(1)); print("live selected in the view: tag \(String(describing: model.tag))")
        map.selectedAnnotations.forEach { map.deselectAnnotation($0, animated: false) }
        try? await Task.sleep(for: .seconds(1)); print("live deselected: tag \(String(describing: model.tag))")
        map.setRegion(MKCoordinateRegion(center: p1, span: area.span), animated: false)
        try? await Task.sleep(for: .seconds(1)); print("live moved in the view: byUser \(model.position.positionedByUser) region set \(model.position.region != nil) camera changes \(model.cameras)")
        // Values.
        print("position automatic: region \(MapCameraPosition.automatic.region != nil) pitch \(MapCameraPosition.automatic.allowsAutomaticPitch) equal \(MapCameraPosition.automatic == .automatic)")
        let u = MapCameraPosition.userLocation(followsHeading: true, fallback: .region(area))
        print("position user: user \(u.followsUserLocation) heading \(u.followsUserHeading) fallback \(u.fallbackPosition?.region != nil) region \(u.region != nil) pitch \(u.allowsAutomaticPitch)")
        let c = MapCameraPosition.camera(MapCamera(centerCoordinate: p1, distance: 5)), r = MapCameraPosition.region(area)
        print("position camera: \(c.camera != nil) pitch \(c.allowsAutomaticPitch) region: camera \(r.camera != nil) rect \(r.rect != nil) pitch \(r.allowsAutomaticPitch) equal \(r == .region(area)) other \(r == c)")
        print("=== end"); fflush(stdout); exit(0)
    }
}
