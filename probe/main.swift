import AppKit
import MapKit
import SwiftUI
#if OWN
import MapOwn
#else
import _MapKit_SwiftUI
#endif
// Prints what Apple's SwiftUI map does: numbers and yes/no only.
@MainActor func settle(_ s: Double = 1) async { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }
func find(_ v: NSView) -> MKMapView? { (v as? MKMapView) ?? v.subviews.lazy.compactMap(find).first }
var windows: [NSWindow] = []
@MainActor func open(_ view: some View) -> NSWindow {
	let w = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
	w.isReleasedWhenClosed = false; w.contentView = NSHostingView(rootView: view.frame(width: 400, height: 300)); w.orderFrontRegardless(); windows.append(w); return w
}
struct Place: Identifiable { let id: Int; var lat: Double; var lon = 20.0; var c: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) } }
let places = [Place(id: 5, lat: 10), Place(id: 6, lat: 11)]
struct KeyK: EnvironmentKey { static let defaultValue = 0 }
extension EnvironmentValues { var probeKey: Int { get { self[KeyK.self] } set { self[KeyK.self] = newValue } } }
final class M: ObservableObject {
	@Published var int: Int?; @Published var str: String?; @Published var places: [Place] = []; @Published var big = false; @Published var key = 1
	@Published var position = MapCameraPosition.automatic; @Published var flag = false
}
nonisolated(unsafe) var state = ""
nonisolated(unsafe) var seen: [Int] = []
struct Pin: View {
	@ObservedObject var m: M; @Environment(\.probeKey) var key; @Environment(\.locale) var locale; @Environment(\.font) var font; @Environment(\.lineLimit) var lines; @Environment(\.colorScheme) var scheme; @Environment(\.isEnabled) var on
	var body: some View { seen.append(key); state = "key \(key) german \(locale.identifier == "de_DE") font \(font != nil) lines \(lines ?? 0) dark \(scheme == .dark) enabled \(on)"; return Color.red.frame(width: m.big ? 40 : 20, height: m.big ? 40 : 20) }
}
struct IntSel<C: MapContent>: View { @ObservedObject var m: M; let content: () -> C; var body: some View { Map(selection: $m.int) { content() } } }
struct StrSel<C: MapContent>: View { @ObservedObject var m: M; let content: () -> C; var body: some View { Map(selection: $m.str) { content() } } }
@MainActor func enabled(_ map: MKMapView) -> String {
	map.annotations.sorted { $0.coordinate.latitude < $1.coordinate.latitude }.map { map.view(for: $0).map { $0.isEnabled ? "yes" : "no" } ?? "none" }.joined(separator: ",")
}
@MainActor func sel(_ map: MKMapView) -> String { map.selectedAnnotations.map { String(format: "%.1f", $0.coordinate.latitude) }.joined(separator: ",") }
@MainActor func intCase<C: MapContent>(_ name: String, _ set: [Int], @MapContentBuilder _ content: @escaping () -> C) async {
	let m = M(), w = open(IntSel(m: m, content: content)); await settle(2)
	guard let map = find(w.contentView!) else { print(name, "no map"); return }
	var out = "\(name) enabled=\(enabled(map))"
	for s in set { m.int = s; await settle(0.6); out += " set\(s)=[\(sel(map))]"; m.int = nil; await settle(0.4) }
	for a in map.annotations.sorted(by: { $0.coordinate.latitude < $1.coordinate.latitude }) { map.selectAnnotation(a, animated: false); await settle(0.6); out += " view\(a.coordinate.latitude)->\(m.int.map(String.init) ?? "nil")" }
	print(out)
}
@MainActor func tags(_ part: Int) async {
	switch part {
	case 0: await intCase("ids", [5, 6]) { ForEach(places) { Marker("a", coordinate: $0.c) } }
	case 1: await intCase("ids-explicit", [5, 50]) { ForEach(places) { Marker("a", coordinate: $0.c).tag($0.id * 10) } }
	case 2: await intCase("ids-outer-tag", [5, 9]) { ForEach(places) { Marker("a", coordinate: $0.c) }.tag(9) }
	case 3: await intCase("ids-keypath", [5, 10]) { ForEach(places, id: \.lat) { Marker("a", coordinate: $0.c) } }
	case 4: await intCase("ids-two", [5]) { ForEach(places) { p in Marker("a", coordinate: p.c); Marker("b", coordinate: .init(latitude: p.lat + 0.5, longitude: 20)) } }
	case 5: await intCase("ids-annotation", [5]) { ForEach(places) { p in Annotation("a", coordinate: p.c) { Color.red.frame(width: 20, height: 20) } } }
	case 6: await intCase("tag-of-other-type", [5]) { ForEach(places) { p in Marker("a", coordinate: p.c).tag("\(p.id)") } }
	case 7: await intCase("tag-group", [7]) { ForEach(places) { p in if p.id == 5 { Marker("a", coordinate: p.c) } else { Marker("b", coordinate: p.c).tag(7) } } }
	case 8: await intCase("nested", [5, 1]) { ForEach(places) { p in ForEach(1 ..< 2, id: \.self) { _ in Marker("a", coordinate: p.c) } } }
	default: break
	}
	guard part == 9 else { return }
	let m = M(), w = open(StrSel(m: m) { ForEach(places) { Marker("a", coordinate: $0.c) } }), n = open(Map { ForEach(places) { Marker("a", coordinate: $0.c) } })
	await settle(2); if let a = find(w.contentView!), let b = find(n.contentView!) {
		var o = "ids-string enabled=\(enabled(a))"; if let x = a.annotations.first { a.selectAnnotation(x, animated: false) }; await settle(0.6); o += " sel=[\(sel(a))] value=\(m.str == nil ? "nil" : "set")"
		print(o); print("no-selection enabled=\(enabled(b))") }
}
func region(_ m: MKMapView) -> String { let r = m.region; return String(format: "%.4f %.4f %.4f", r.center.latitude, r.center.longitude, r.span.latitudeDelta) }
struct Auto: View { @ObservedObject var m: M; var body: some View { Map { ForEach(m.places) { Marker("a", coordinate: $0.c) } } } }
struct AutoBound: View { @ObservedObject var m: M; var body: some View { Map(position: $m.position) { ForEach(m.places) { Marker("a", coordinate: $0.c) } } } }
@MainActor func automatic(_ bound: Bool) async {
	let m = M(), w = bound ? open(AutoBound(m: m)) : open(Auto(m: m)), name = bound ? "auto-bound" : "auto"; await settle(2)
	guard let map = find(w.contentView!) else { return }
	print(name, "empty", region(map)); m.places = places; await settle(1.5); print(name, "two", region(map))
	m.places.append(Place(id: 7, lat: 20)); await settle(1.5); print(name, "three", region(map))
	m.places[2].lat = 30; await settle(1.5); print(name, "moved", region(map))
	_ = m.places.popLast(); await settle(1.5); print(name, "removed", region(map))
	map.setRegion(.init(center: .init(latitude: 40, longitude: 50), span: .init(latitudeDelta: 2, longitudeDelta: 2)), animated: false); await settle(1); print(name, "by code", region(map), "positionedByUser", m.position.positionedByUser)
	m.places.append(Place(id: 8, lat: 0)); await settle(1.5); print(name, "after code", region(map))
	m.places = []; await settle(1.5); print(name, "none", region(map))
	if bound { m.position = .region(.init(center: .init(latitude: 1, longitude: 2), span: .init(latitudeDelta: 2, longitudeDelta: 2))); await settle(); m.position = .automatic; m.places = places; await settle(1.5); print(name, "again", region(map)) }
}
struct Ann: View { @ObservedObject var m: M; let anchor: UnitPoint
	var body: some View { Map(initialPosition: .region(.init(center: places[0].c, span: .init(latitudeDelta: 2, longitudeDelta: 2)))) { Annotation("abc", coordinate: places[0].c, anchor: anchor) { Pin(m: m) } }.environment(\.probeKey, m.key).environment(\.locale, Locale(identifier: "de_DE")).font(.largeTitle).lineLimit(3).environment(\.colorScheme, .dark).disabled(true) } }
@MainActor func sizes(_ anchor: UnitPoint, _ name: String) async {
	seen = []; let m = M(), w = open(Ann(m: m, anchor: anchor)); await settle(2)
	guard let map = find(w.contentView!), let a = map.annotations.first, let v = map.view(for: a) else { print(name, "no view"); return }
	func p() -> String { let f = v.superview!.convert(v.frame, to: map), q = map.convert(a.coordinate, toPointTo: map); return String(format: "size %.1fx%.1f origin-place %.1f %.1f offset %.1f %.1f flipped %@", f.width, f.height, f.minX - q.x, f.minY - q.y, v.centerOffset.x, v.centerOffset.y, map.isFlipped ? "yes" : "no") }
	print(name, p()); m.big = true; await settle(); print(name, "big", p()); m.key = 7; await settle(); print(name, "keys", Set(seen).sorted(), state)
}
@MainActor func others() async {
	let g = LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)
	let w = open(Map { Marker("a", coordinate: places[0].c).tint(g); Marker("b", coordinate: places[1].c).tint(.red) }.tint(.green)), x = open(Map { ForEach(places) { Marker("a", coordinate: $0.c).tint(g) }.tint(.green) })
	await settle(2)
	for w in [w, x] { if let map = find(w.contentView!) { print("tints", map.annotations.sorted { $0.coordinate.latitude < $1.coordinate.latitude }.map { a in (map.view(for: a) as? MKMarkerAnnotationView)?.markerTintColor?.usingColorSpace(.sRGB).map { String(format: "%.1f %.1f %.1f", $0.redComponent, $0.greenComponent, $0.blueComponent) } ?? "nil" }) } }
	let m = M(); m.int = 5; let s = open(IntSel(m: m) { ForEach(places) { Marker("a", coordinate: $0.c).tag($0.id) } }); await settle(2)
	if let map = find(s.contentView!), let a = map.selectedAnnotations.first { map.deselectAnnotation(a, animated: false); map.selectAnnotation(a, animated: false); await settle(); print("reselect", sel(map), m.int ?? -1) } else { print("reselect none") }
}
setvbuf(stdout, nil, _IONBF, 0)
NSApplication.shared.setActivationPolicy(.accessory)
Task { @MainActor in
	let a = CommandLine.arguments.last!
	switch a {
	case "auto": await automatic(false)
	case "bound": await automatic(true)
	case "center": await sizes(.center, a)
	case "bottom": await sizes(.bottom, a)
	case "others": await others()
	default: await tags(Int(a) ?? 0)
	}
	exit(0)
}
NSApplication.shared.run()
