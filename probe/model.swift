// Black-box measurements of PencilKit's documented data model on macOS.
import AppKit
import PencilKit

setvbuf(stdout, nil, _IONBF, 0)
func f(_ v: CGFloat) -> String { String(format: "%.4f", Double(v)) }
func f(_ r: CGRect) -> String { r.isNull ? "null" : r.isInfinite ? "infinite" : "(\(f(r.minX)) \(f(r.minY)) \(f(r.width)) \(f(r.height)))" }
func f(_ p: PKStrokePoint) -> String {
	"loc(\(f(p.location.x)) \(f(p.location.y))) t\(f(p.timeOffset)) size(\(f(p.size.width)) \(f(p.size.height))) op\(f(p.opacity)) force\(f(p.force)) az\(f(p.azimuth)) alt\(f(p.altitude))"
}
func point(_ x: CGFloat, _ y: CGFloat, _ t: Double, _ s: CGFloat = 4, _ a: CGFloat = 1, _ force: CGFloat = 1) -> PKStrokePoint {
	PKStrokePoint(location: CGPoint(x: x, y: y), timeOffset: t, size: CGSize(width: s, height: s), opacity: a, force: force, azimuth: 0.5, altitude: 1)
}
let section = CommandLine.arguments[1], argument = CommandLine.arguments.count > 2 ? Int(CommandLine.arguments[2])! : 0
let date = Date(timeIntervalSinceReferenceDate: 1000)
let inks: [PKInkingTool.InkType] = [.pen, .pencil, .marker, .monoline, .fountainPen, .watercolor, .crayon]

if section == "constants" {
print("== constants")
for name in ["Pen", "Pencil", "Marker", "Monoline", "FountainPen", "Watercolor", "Crayon", "Reed"] {
	let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "PKInkType" + name)
	print("PKInkType" + name, symbol.map { $0.load(as: NSString.self) as String } ?? "missing")
}
print("type identifier", PKAppleDrawingTypeIdentifier)
for t in inks { print(t, t.rawValue, "default", f(t.defaultWidth), "valid", f(t.validWidthRange.lowerBound), f(t.validWidthRange.upperBound)) }
print("reed", PKInkingTool.InkType(rawValue: "com.apple.ink.reed").map { "\($0)" } ?? "nil", "unknown", PKInkingTool.InkType(rawValue: "x").map { "\($0)" } ?? "nil")
print("sizes InkType", MemoryLayout<PKInkingTool.InkType>.size, "PKStroke", MemoryLayout<PKStroke>.size, "PKDrawing", MemoryLayout<PKDrawing>.size, "PKInk", MemoryLayout<PKInk>.size, "PKStrokePath", MemoryLayout<PKStrokePath>.size, "PKStrokePoint", MemoryLayout<PKStrokePoint>.size)

print("== point")
print(f(point(1.23456, -7.5, 0.25, 3.3, 0.4, 0.7)))
print(f(point(1, 2, 0, 0, 2, 9)), "|", f(point(1, 2, -1, -3, -1, -1)))

for a in [0.0, 0.1, 1, 3, 6.2, 6.3, -1] { let q = PKStrokePoint(location: .zero, timeOffset: 1.23456789, size: CGSize(width: 1.00001, height: 700), opacity: 0.333333, force: 0.333333, azimuth: a, altitude: a); print("  angle", a, q.azimuth, q.altitude, q.opacity, q.force, q.timeOffset, q.size) }
}
if section == "path" {
let n = argument
do {
	var pts: [PKStrokePoint] = []
	for i in 0..<n {
		let x = CGFloat(i * i) * 10, y = CGFloat(i % 2) * 30, t = Double(i) * 0.1
		let width = 4 + CGFloat(i), opacity = 1 - CGFloat(i) * 0.1
		pts.append(point(x, y, t, width, opacity))
	}
	let path = PKStrokePath(controlPoints: pts, creationDate: date)
	print("n", n, "count", path.count, "date", path.creationDate.timeIntervalSinceReferenceDate)

	for u in stride(from: CGFloat(0), through: CGFloat(n - 1), by: 0.5) { print("  at", f(u), f(path.interpolatedPoint(at: u))) }
	let byDistance: CGFloat = path.parametricValue(0, offsetBy: PKStrokePath.InterpolatedSlice.Stride.distance(5))
	let byTime: CGFloat = path.parametricValue(0, offsetBy: PKStrokePath.InterpolatedSlice.Stride.time(0.05))
	let byStep: CGFloat = path.parametricValue(0, offsetBy: PKStrokePath.InterpolatedSlice.Stride.parametricStep(0.3))
	print("  offset distance 5:", f(byDistance), "time .05:", f(byTime), "step .3:", f(byStep))
	var places: [String] = []
	for q in path.interpolatedPoints(by: PKStrokePath.InterpolatedSlice.Stride.distance(20)) { places.append(f(q.location.x) + "," + f(q.location.y)) }
	print("  by distance 20:", places.joined(separator: " "))
}
}

let line = [point(10, 10, 0, 6), point(40, 20, 0.1, 6), point(80, 10, 0.2, 6), point(120, 50, 0.3, 6)]
if section == "bounds" {
print("== stroke bounds")
for t in inks {
	let s = PKStroke(ink: PKInk(t, color: .black), path: PKStrokePath(controlPoints: line, creationDate: date))
	print(t, "render", f(s.renderBounds), "ink", s.ink.inkType, "mask", s.mask == nil, "masked", s.maskedPathRanges.map { "\(f($0.lowerBound))...\(f($0.upperBound))" })
}
for w in [CGFloat(1), 2, 10, 40] {
	let s = PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: [point(0, 0, 0, w), point(100, 0, 1, w)], creationDate: date))
	print("pen width", f(w), f(s.renderBounds))
}
}
let turned = PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: line, creationDate: date), transform: CGAffineTransform(scaleX: 2, y: 3).translatedBy(x: 5, y: 7))
if section == "turned" { print("transformed stroke", f(turned.renderBounds), turned.transform)
	let masked = PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: line, creationDate: date), transform: CGAffineTransform(scaleX: 2, y: 2), mask: NSBezierPath(rect: CGRect(x: 0, y: 0, width: 80, height: 80)))
	print("masked, scaled by 2", f(masked.renderBounds), masked.maskedPathRanges.map { "\(f($0.lowerBound))...\(f($0.upperBound))" })
}

if section == "empty" { print("== drawing")
print("empty", f(PKDrawing().bounds), PKDrawing().strokes.count, PKDrawing().dataRepresentation().count) }
var drawing = PKDrawing(strokes: [PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: line, creationDate: date)), turned])
let copy = drawing
if section == "drawing" {
print("bounds", f(drawing.bounds), "content version", drawing.requiredContentVersion.rawValue)
drawing.transform(using: CGAffineTransform(translationX: 100, y: 0))
print("moved", f(drawing.bounds), "strokes' transforms", drawing.strokes.map { "\($0.transform)" }, "copy unchanged", f(copy.bounds))
}
if section == "data" {
drawing.transform(using: CGAffineTransform(translationX: 100, y: 0))
print("equal to itself", copy == copy, "moved equal", copy == drawing)
let data = copy.dataRepresentation()
print("data", data.count, "same twice", data == copy.dataRepresentation())
for (name, d) in [("round trip", data), ("empty data", Data()), ("garbage", Data([1, 2, 3, 4, 5, 6, 7, 8])), ("truncated", data.prefix(data.count / 2)), ("empty drawing", PKDrawing().dataRepresentation())] {
	do {
		let back = try PKDrawing(data: d)
		print(name, "strokes", back.strokes.count, f(back.bounds), "equal", back == copy)
		if let s = back.strokes.first { for p in s.path { print("  ", f(p)) }; print("  ", s.ink.inkType, s.ink.color, s.path.creationDate.timeIntervalSinceReferenceDate, s.transform) }
	} catch let e as NSError { print(name, "error", e.domain, e.code) }
}
print("json type", (try? JSONEncoder().encode(copy)).map { String(decoding: $0.prefix(60), as: UTF8.self) } ?? "none")

}
if section == "objc" {
print("== Objective-C")
for name in ["PKDrawing", "PKStroke", "PKStrokePath", "PKStrokePoint", "PKInk", "PKInkingTool", "PKImageRenderer", "PKToolPicker", "PKScribbleInteraction"] {
	guard let c = NSClassFromString(name) else { print(name, "missing"); continue }
	print(name, "superclass", c.superclass().map { NSStringFromClass($0) } ?? "nil", "copying", c is NSCopying.Type, "mutable copying", c is NSMutableCopying.Type, "secure coding", c is NSSecureCoding.Type)
}
}
