import AppKit
import MapKit
import SwiftUI
func find(_ v: NSView) -> MKMapView? { (v as? MKMapView) ?? v.subviews.lazy.compactMap(find).first }
func rgb(_ c: NSColor?) -> String { guard let c = c?.usingColorSpace(.sRGB) else { return "none" }; return String(format: "%.3f %.3f %.3f %.3f", c.redComponent, c.greenComponent, c.blueComponent, c.alphaComponent) }
@main struct Main { @MainActor static func main() async {
	NSApplication.shared.setActivationPolicy(.regular)
	let two = Gradient(colors: [Color(red: 0.2, green: 0.4, blue: 0.6), .blue])
	let styles: [(String, AnyShapeStyle)] = [("red", AnyShapeStyle(.red)), ("red.gradient", AnyShapeStyle(Color.red.gradient)), ("own.gradient", AnyShapeStyle(Color(red: 0.2, green: 0.4, blue: 0.6).gradient)), ("linear", AnyShapeStyle(LinearGradient(gradient: two, startPoint: .top, endPoint: .bottom))), ("gradient", AnyShapeStyle(AnyGradient(two))), ("radial", AnyShapeStyle(RadialGradient(gradient: two, center: .center, startRadius: 0, endRadius: 9)))]
	for (i, s) in styles.enumerated() {
		let w = NSWindow(contentRect: NSRect(x: 20 + i * 30, y: 60, width: 400, height: 300), styleMask: [.titled], backing: .buffered, defer: false); w.isReleasedWhenClosed = false
		let at = CLLocationCoordinate2D(latitude: 10, longitude: 20)
		w.contentView = NSHostingView(rootView: Map { Marker("abc", coordinate: at).tint(s.1) }.frame(width: 400, height: 300)); w.orderFrontRegardless(); try? await Task.sleep(nanoseconds: 2_500_000_000)
		let m = find(w.contentView!); print("tint \(s.0): \(rgb(m?.annotations.first.flatMap { (m!.view(for: $0) as? MKMarkerAnnotationView)?.markerTintColor }))"); w.orderOut(nil)
	}
	print("Color.red itself \(rgb(NSColor(Color.red)))"); let e = EnvironmentValues(); let r = Color.red.resolve(in: e); print("resolved \(r.red) \(r.green) \(r.blue)")
	exit(0) } }
