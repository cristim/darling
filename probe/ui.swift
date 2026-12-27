import AppKit
import MapKit
import SwiftUI
final class M: ObservableObject { @Published var position: MapCameraPosition = .automatic; @Published var marks = [0.0, 3.0]; var continuous = 0, end = 0; @Published var id = 0; @Published var shown = true }
struct V: View { @ObservedObject var m: M; var body: some View { if m.shown { Map(position: $m.position) { ForEach(m.marks, id: \.self) { Marker("m", coordinate: CLLocationCoordinate2D(latitude: $0 / 3, longitude: $0)) } }.onMapCameraChange(frequency: .continuous) { _ in m.continuous += 1 }.onMapCameraChange(frequency: .onEnd) { _ in m.end += 1 }.id(m.id) } } }
func run(_ s: Double) { RunLoop.current.run(until: Date(timeIntervalSinceNow: s)); while let e = NSApp.nextEvent(matching: .any, until: nil, inMode: .default, dequeue: true) { NSApp.sendEvent(e) } }
func find(_ v: NSView) -> MKMapView? { if let m = v as? MKMapView { return m }; for s in v.subviews { if let m = find(s) { return m } }; return nil }
@main struct P { static func main() {
    setvbuf(stdout, nil, _IONBF, 0); let app = NSApplication.shared; app.setActivationPolicy(.regular); app.finishLaunching()
    let m = M(); let w = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 600, height: 400), styleMask: .titled, backing: .buffered, defer: false); w.contentView = NSHostingView(rootView: V(m: m)); w.setContentSize(NSSize(width: 600, height: 400)); w.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true); run(3)
    var map: MKMapView? = find(w.contentView!); print("map view found", map != nil); var n = 0
    func ev(_ t: NSEvent.EventType, _ x: Double, _ y: Double, _ c: Int) { n += 1; app.postEvent(NSEvent.mouseEvent(with: t, location: NSPoint(x: x, y: 400 - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: n, clickCount: c, pressure: t == .leftMouseUp ? 0 : 1)!, atStart: false); run(0.04) }
    func drag(_ x: Double, _ y: Double, _ dx: Double, _ dy: Double, _ middle: () -> Void = {}) { ev(.leftMouseDown, x, y, 1); for i in 1...10 { ev(.leftMouseDragged, x + dx * Double(i) / 10, y + dy * Double(i) / 10, 1); if i == 5 { middle() } }; run(0.5); ev(.leftMouseUp, x + dx, y + dy, 1); run(2) }
    func say(_ t: String) { let p = m.position; print(t, "user", p.positionedByUser, "auto", p == .automatic, "camera", p.camera != nil, "region", p.region != nil, "rect", p.rect != nil, "item", p.item != nil, "followsUser", p.followsUserLocation, "center", map.map { String(format: "%.3f %.3f width %.3f", $0.centerCoordinate.latitude, $0.centerCoordinate.longitude, $0.region.span.longitudeDelta) } ?? "-", "continuous", m.continuous, "end", m.end); m.continuous = 0; m.end = 0 }
    say("start"); drag(150, 300, 60, 40); say("drag"); m.id += 1; run(2); map = find(w.contentView!); say("another id"); drag(150, 300, 60, 40); say("drag"); m.shown = false; run(1); m.shown = true; run(2); map = find(w.contentView!); say("hidden and shown")
    let kept = m.position; m.position = .automatic; run(2); say("automatic"); print("equal to the kept one", m.position == kept); m.position = kept; run(2); say("kept position again"); drag(150, 300, 60, 40); print("two user positions equal", m.position == kept)
    struct C: View { @ObservedObject var m: M; var body: some View { Map(position: .constant(.automatic)) { ForEach(m.marks, id: \.self) { Marker("m", coordinate: CLLocationCoordinate2D(latitude: $0 / 3, longitude: $0)) } }.onMapCameraChange(frequency: .onEnd) { _ in m.end += 1 } } }
    m.marks = [0, 3]; w.contentView = NSHostingView(rootView: C(m: m)); run(3); map = find(w.contentView!); say("constant"); drag(150, 300, 60, 40); say("constant, drag"); m.id += 1; run(1); say("constant, update"); m.marks.append(9); run(2); say("constant, marker added")
} }
