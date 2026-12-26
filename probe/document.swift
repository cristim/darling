import CoreGraphics
import Foundation
import PaperKit
import PencilKit
import UIKit
setvbuf(stdout, nil, _IONBF, 0)
func stroke(_ x: CGFloat, _ y: CGFloat, _ length: CGFloat = 100) -> PKStroke {
	let points = [0, 1, 2, 3].map { (i: CGFloat) -> PKStrokePoint in
		PKStrokePoint(location: CGPoint(x: x + i * length / 3, y: y), timeOffset: Double(i) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))
}
let drawing = PKDrawing(strokes: [stroke(50, 50)])
let box = CGRect(x: 0, y: 0, width: 300, height: 200)
print("drawing bounds", drawing.bounds)
var a = PaperMarkup(bounds: box)
print("empty: bounds", a.bounds, "frame", a.contentsRenderFrame)
print("two empty equal", PaperMarkup(bounds: box) == PaperMarkup(bounds: box), "copy equal", { let b = a; return b == a }())
let empty = a
a.append(contentsOf: drawing)
print("one drawing: bounds", a.bounds, "frame", a.contentsRenderFrame, "equal to empty", a == empty)
var same = empty; same.append(contentsOf: drawing); print("same drawing twice separately equal", same == a)
var none = empty; none.append(contentsOf: PKDrawing()); print("empty drawing appended equal", none == empty, none.contentsRenderFrame)
a.bounds = CGRect(x: 10, y: 20, width: 100, height: 50); print("smaller bounds: bounds", a.bounds, "frame", a.contentsRenderFrame)
a.bounds = box; print("bounds back: equal", a == same)
var t = same; t.transformContent(CGAffineTransform(translationX: 30, y: 40)); print("moved: bounds", t.bounds, "frame", t.contentsRenderFrame)
t = same; t.transformContent(CGAffineTransform(scaleX: 2, y: 2)); print("scaled: bounds", t.bounds, "frame", t.contentsRenderFrame)
t = same; t.transformContent(.identity); print("identity equal", t == same)
var other = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 1000, height: 1000)); other.append(contentsOf: PKDrawing(strokes: [stroke(400, 400)]))
var both = same; both.append(contentsOf: other); print("both: bounds", both.bounds, "frame", both.contentsRenderFrame)
var outside = empty; outside.append(contentsOf: PKDrawing(strokes: [stroke(280, 190)])); print("over the edge: frame", outside.contentsRenderFrame)
