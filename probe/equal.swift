import AppKit
import PencilKit
setvbuf(stdout, nil, _IONBF, 0)
func stroke(_ x: CGFloat = 0, _ time: Double = 1000) -> PKStroke {
	let points = [CGFloat(0), 30, 60, 90].map { PKStrokePoint(location: CGPoint(x: x + $0, y: 0), timeOffset: Double($0) / 100, size: CGSize(width: 4, height: 4), opacity: 1, force: 1, azimuth: 0, altitude: 1) }
	return PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: time)))
}
let s = stroke(), a = PKDrawing(strokes: [s])
print("empty bounds null", PKDrawing().bounds.isNull)
print("two empty", PKDrawing() == PKDrawing())
let e = PKDrawing()
print("empty and its copy", e == { var c = e; c.strokes = []; return c }())
print("same stroke, two drawings", a == PKDrawing(strokes: [s]))
print("equal strokes, two drawings", a == PKDrawing(strokes: [stroke()]))
print("from its strokes", a == PKDrawing(strokes: a.strokes))
var b = a; b.strokes = a.strokes; print("strokes set to themselves", a == b)
b = a; b.strokes = [s]; print("strokes set to the first stroke", a == b)
b = a; b.strokes.append(stroke(5)); print("one stroke more", a == b); b.strokes.removeLast(); print("and removed", a == b)
print("moved by nothing", a == a.transformed(using: .identity))
print("moved", a == a.transformed(using: CGAffineTransform(translationX: 1, y: 0)))
print("moved there and back", a == a.transformed(using: CGAffineTransform(translationX: 1, y: 0)).transformed(using: CGAffineTransform(translationX: -1, y: 0)))
print("moved twice the same", a.transformed(using: CGAffineTransform(translationX: 1, y: 0)) == a.transformed(using: CGAffineTransform(translationX: 1, y: 0)))
print("plus an empty one", a == a.appending(PKDrawing()), PKDrawing().appending(a) == a)
let r1 = try! PKDrawing(data: a.dataRepresentation()), r2 = try! PKDrawing(data: a.dataRepresentation())
print("read back", a == r1, r1 == r2)
let e1 = try! PKDrawing(data: e.dataRepresentation()); print("empty read back", e == e1)
print("read back and moved", a == r1.transformed(using: CGAffineTransform(translationX: 1, y: 0)))
print("as objects", (a as PKDrawingReference).isEqual(PKDrawing(strokes: [s]) as PKDrawingReference), (a as PKDrawingReference).isEqual(a as PKDrawingReference), (a as PKDrawingReference).isEqual(r1 as PKDrawingReference))
print("same data", a.dataRepresentation() == PKDrawing(strokes: [s]).dataRepresentation())
