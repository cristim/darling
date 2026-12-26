import AppKit
import PencilKit
setvbuf(stdout, nil, _IONBF, 0)
func point(_ x: CGFloat, _ y: CGFloat = 0, time: Double = 0, w: CGFloat = 4, h: CGFloat = 4, opacity: CGFloat = 1, force: CGFloat = 1) -> PKStrokePoint {
	PKStrokePoint(location: CGPoint(x: x, y: y), timeOffset: time, size: CGSize(width: w, height: h), opacity: opacity, force: force, azimuth: 0, altitude: 1)
}
let part = CommandLine.arguments[1]
let path = PKStrokePath(controlPoints: (0..<4).map { point(CGFloat($0) * 30, time: Double($0) * 0.1) }, creationDate: Date())
typealias Stride = PKStrokePath.InterpolatedSlice.Stride
func walk(_ name: String, _ slice: PKStrokePath.InterpolatedSlice) {
	var xs: [String] = []
	for p in slice { xs.append(String(format: "%.3f", p.location.x / 30)); if xs.count == 40 { xs.append("..."); break } }
	print(name, xs.count, xs.joined(separator: " "))
}
switch part {
case "reed":
	if let reed = PKInkingTool.InkType(rawValue: "com.apple.ink.reedcalligraphy") {
		print("reed", reed, reed.defaultWidth, reed.validWidthRange)
		for w in [CGFloat(1), 2, 4, 6, 10, 20, 40] {
			for (h, a) in [(w, 0.5), (w, 1.5), (w / 2, 0.5)] {
				let ps = [0, 200].map { PKStrokePoint(location: CGPoint(x: $0, y: 0), timeOffset: 0, size: CGSize(width: w, height: h), opacity: 1, force: 1, azimuth: a, altitude: 1) }
				let r = PKStroke(ink: PKInk(reed, color: .black), path: PKStrokePath(controlPoints: ps, creationDate: Date()), transform: CGAffineTransform(scaleX: 100, y: 100)).renderBounds
				print("  w", w, "h", h, "azimuth", a, String(format: "left %.2f top %.2f", -r.minX / 100, -r.minY / 100))
			}
		}
	} else { print("reed nil") }
case "limits":
	for v in [CGFloat(10), 50, 65, 66, 100, 700, 5000, -5] { let p = point(0, w: v, h: v, opacity: v, force: v); print(v, "size", p.size, "opacity", p.opacity, "force", p.force) }
	for v in [1e3, 1e5, 1e7, 1e30] { let p = point(v, time: v); print(v, "location", p.location, "time", p.timeOffset) }
case "steps":
	walk("step 1", path.interpolatedPoints(by: Stride.parametricStep(1)))
	walk("step .4", path.interpolatedPoints(by: Stride.parametricStep(0.4)))
	walk("step .4 in 0.5...2", path.interpolatedPoints(in: 0.5...2, by: Stride.parametricStep(0.4)))
	walk("time .07", path.interpolatedPoints(by: Stride.time(0.07)))
	walk("time .07 in 0.5...2", path.interpolatedPoints(in: 0.5...2, by: Stride.time(0.07)))
	walk("distance 20", path.interpolatedPoints(by: Stride.distance(20)))
	walk("distance 20 in 0.5...2", path.interpolatedPoints(in: 0.5...2, by: Stride.distance(20)))
	print("beyond", path.parametricValue(2.5, offsetBy: Stride.parametricStep(5)), path.parametricValue(2.5, offsetBy: Stride.time(5)), path.parametricValue(2.5, offsetBy: Stride.distance(500)))
	print("back", path.parametricValue(2.5, offsetBy: Stride.parametricStep(-1)), path.parametricValue(2.5, offsetBy: Stride.time(-0.1)), path.parametricValue(2.5, offsetBy: Stride.distance(-30)))
	print("before", path.parametricValue(0.5, offsetBy: Stride.parametricStep(-5)), path.parametricValue(0.5, offsetBy: Stride.time(-5)), path.parametricValue(0.5, offsetBy: Stride.distance(-500)))
	print("zero", path.parametricValue(1.5, offsetBy: Stride.parametricStep(0)), path.parametricValue(1.5, offsetBy: Stride.time(0)), path.parametricValue(1.5, offsetBy: Stride.distance(0)))
	let ref = path as PKStrokePathReference
	for (name, step) in [("objc step .4", 0.4)] { var xs: [CGFloat] = []; ref.enumerateInterpolatedPoints(in: PKFloatRange(lowerBound: 0, upperBound: 3), strideByParametricStep: step) { p, stop in xs.append(p.location.x / 30); if xs.count > 40 { stop.pointee = true } }; print(name, xs) }
case "zerotime": walk("time 0", path.interpolatedPoints(by: Stride.time(0)))
case "zerostep": walk("step 0", path.interpolatedPoints(by: Stride.parametricStep(0)))
case "zerodistance": walk("distance 0", path.interpolatedPoints(by: Stride.distance(0)))
case "minus": walk("step -1", path.interpolatedPoints(by: Stride.parametricStep(-1)))
case "mask":
	let mask = NSBezierPath(ovalIn: NSRect(x: 10, y: -10, width: 40, height: 20)); mask.windingRule = .evenOdd
	let d = PKDrawing(strokes: [PKStroke(ink: PKInk(.pen, color: NSColor(srgbRed: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)), path: path, mask: mask)])
	let s = try! PKDrawing(data: d.dataRepresentation()).strokes[0]
	print("mask", s.mask?.elementCount ?? -1, mask.elementCount, s.mask?.bounds ?? .zero, s.mask?.windingRule.rawValue ?? 9, "color", s.ink.color)
	let turned = PKStroke(ink: PKInk(.pen, color: .red), path: path, transform: CGAffineTransform(rotationAngle: .pi / 6))
	print("turned 30 degrees", turned.renderBounds)
default: break
}
