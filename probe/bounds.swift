import AppKit
import PencilKit
setvbuf(stdout, nil, _IONBF, 0)
let names: [(String, PKInkingTool.InkType)] = [("pen", .pen), ("pencil", .pencil), ("marker", .marker), ("monoline", .monoline), ("fountainPen", .fountainPen), ("watercolor", .watercolor), ("crayon", .crayon)]
func bounds(_ ink: PKInkingTool.InkType, _ w: CGFloat, _ h: CGFloat, _ dx: CGFloat, _ dy: CGFloat, azimuth: CGFloat = 0.5) -> String {
	var points: [PKStrokePoint] = []
	for i in 0..<2 { points.append(PKStrokePoint(location: CGPoint(x: CGFloat(i) * dx, y: CGFloat(i) * dy), timeOffset: Double(i), size: CGSize(width: w, height: h), opacity: 1, force: 1, azimuth: azimuth, altitude: 1)) }
	let s = PKStroke(ink: PKInk(ink, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()), transform: CGAffineTransform(scaleX: 100, y: 100))
	let r = s.renderBounds
	return String(format: "left %.2f top %.2f right %.2f bottom %.2f", -r.minX / 100, -r.minY / 100, r.maxX / 100 - dx, r.maxY / 100 - dy)
}
for (name, ink) in names {
	for w in [CGFloat(0.5), 1, 2, 4, 6, 10, 20, 40, 60] { print(name, "size", w, bounds(ink, w, w, 200, 0)) }
	print(name, "vertical 10", bounds(ink, 10, 10, 0, 200))
	print(name, "20 by 10", bounds(ink, 20, 10, 200, 0))
	print(name, "10 azimuth 1.5", bounds(ink, 10, 10, 200, 0, azimuth: 1.5))
}
for name in ["PKDrawing", "PKStroke", "PKStrokePath", "PKStrokePoint", "PKInk", "PKInkingTool", "PKTool", "PKFloatRange", "PKImageRenderer"] {
	guard let c: AnyClass = objc_getClass(name) as? AnyClass else { print(name, "missing"); continue }
	let has = { (p: String) in objc_getProtocol(p).map { class_conformsToProtocol(c, $0) } ?? false }
	print(name, "superclass", class_getSuperclass(c).map { NSStringFromClass($0) } ?? "none", "NSCopying", has("NSCopying"), "NSCoding", has("NSCoding"), "NSSecureCoding", has("NSSecureCoding"))
}
