// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// The drawing model of PencilKit, through its Swift value types.

import AppKit
import PencilKit

var failures = 0
func check(_ condition: Bool, _ what: String) {
	print(condition ? "ok:" : "FAIL:", what)
	if !condition { failures += 1 }
}
setvbuf(stdout, nil, _IONBF, 0)

func point(_ x: CGFloat, _ y: CGFloat, _ time: Double) -> PKStrokePoint {
	PKStrokePoint(location: CGPoint(x: x, y: y), timeOffset: time, size: CGSize(width: 4, height: 4), opacity: 1, force: 1, azimuth: 0, altitude: 1)
}

let path = PKStrokePath(controlPoints: [point(0, 0, 0), point(30, 0, 0.1), point(60, 0, 0.2), point(90, 0, 0.3)], creationDate: Date(timeIntervalSinceReferenceDate: 1000))
let middle = path.interpolatedPoint(at: 1.5)
check(abs(middle.location.x - 45) < 0.01 && abs(middle.timeOffset - 0.15) < 0.001, "the middle of an even line")
check(abs(path.parametricValue(1, offsetBy: .distance(15)) - 1.5) < 0.01, "an offset by distance")
check(abs(path.parametricValue(1, offsetBy: .time(0.05)) - 1.5) < 0.01, "an offset by time")

let ink = PKInk(.pen, color: .red)
let stroke = PKStroke(ink: ink, path: path)
check(stroke.renderBounds.minX <= 0.01 && stroke.renderBounds.maxX >= 89.99, "a stroke covers its points")

var drawing = PKDrawing(strokes: [stroke])
let before = drawing.bounds, original = drawing
drawing.transform(using: CGAffineTransform(translationX: 100, y: 0))
check(abs(drawing.bounds.minX - before.minX - 100) < 0.01, "a transform moves the drawing")
check(original.bounds == before, "a copy keeps its place")

do {
	let back = try PKDrawing(data: drawing.dataRepresentation())
	check(back.strokes.count == 1 && back.bounds == drawing.bounds, "a drawing survives its data")
	let read = back.strokes[0]
	check(read.ink.inkType == .pen && read.path.count == 4 && read.path.creationDate == path.creationDate, "ink, points and date survive too")
} catch { check(false, "reading the data failed: \(error)") }
do { _ = try PKDrawing(data: Data([1, 2, 3])); check(false, "wrong data must throw") } catch { check(true, "wrong data throws") }
check(PKInkingTool.InkType(rawValue: "com.apple.ink.marker") == .marker && PKInkingTool.InkType(rawValue: "x") == nil, "ink types by name")

// Values measured on macOS 26.7.3.
func near(_ a: CGFloat, _ b: CGFloat, _ by: CGFloat = 0.001) -> Bool { abs(a - b) <= by }
let curve = PKStrokePath(controlPoints: [point(0, 0, 0), point(10, 30, 0.1), point(40, 0, 0.2)], creationDate: Date())
check(near(curve.parametricValue(0, offsetBy: .distance(5)), 0.1931), "a distance is spread evenly over a segment")
let on = curve.interpolatedPoint(at: 0.5).location
check(near(on.x, 5.4167) && near(on.y, 13.75), "a curve that is not straight")
let odd = PKStrokePoint(location: .zero, timeOffset: 0, size: .zero, opacity: 2, force: -1, azimuth: 6.2, altitude: 3)
let walk = curve.interpolatedPoints(by: .distance(20)).map(\.location)
check(walk.count == 5 && near(walk[1].x, 9.2603) && near(walk[1].y, 18.564) && near(walk[4].x, 40), "a walk by distance, with the end")
check(near(odd.opacity, 2) && odd.force == 0 && near(odd.azimuth, 6.2 - 2 * .pi) && near(odd.altitude, .pi / 2), "limits of a point")
let bent = PKStrokePath(controlPoints: [point(10, 10, 0), point(40, 20, 0.1), point(80, 10, 0.2), point(120, 50, 0.3)], creationDate: Date())
let masked = PKStroke(ink: ink, path: bent, transform: CGAffineTransform(scaleX: 2, y: 2), mask: NSBezierPath(rect: NSRect(x: 0, y: 0, width: 80, height: 80)))
check(masked.renderBounds == CGRect(x: 0, y: 0, width: 160, height: 160), "a mask gives the bounds")
check(masked.maskedPathRanges.count == 1 && near(masked.maskedPathRanges[0].lowerBound, 0) && near(masked.maskedPathRanges[0].upperBound, 0.9517, 0.04), "the part inside a mask")
for (type, box) in [(PKInkingTool.InkType.pen, CGRect(x: 5, y: 5, width: 120, height: 50)), (.marker, CGRect(x: 5, y: 6, width: 120, height: 48)),
	(.fountainPen, CGRect(x: 5, y: 7, width: 120, height: 46)), (.crayon, CGRect(x: 1, y: 1, width: 128, height: 58))] {
	let places: [(CGFloat, CGFloat)] = [(10, 10), (40, 20), (80, 10), (120, 50)]
	let points = places.map { PKStrokePoint(location: CGPoint(x: $0.0, y: $0.1), timeOffset: 0, size: CGSize(width: 6, height: 6), opacity: 1, force: 1, azimuth: 0.5, altitude: 1) }
	let s = PKStroke(ink: PKInk(type, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()))
	check(s.renderBounds == box, "the bounds of \(type.rawValue)")
}
check(PKDrawing().bounds.isNull, "an empty drawing has no bounds")
let copied = original
check(copied == original, "a copy is equal")
check(PKDrawing(strokes: [stroke]) != original && PKDrawing() != PKDrawing(), "the same strokes in another drawing are not")
check(original.transformed(using: .identity) != original, "a transform gives another drawing, even if nothing moves")
check(original.appending(PKDrawing()) == original && PKDrawing().appending(original) != original, "adding nothing gives the same drawing")
if let read = try? PKDrawing(data: original.dataRepresentation()) { check(read == original, "a drawing read from its data is equal") } else { check(false, "the data cannot be read") }

print(failures == 0 ? "PASS: pencilkit_drawing" : "FAIL: \(failures) checks")
exit(failures == 0 ? 0 : 1)
