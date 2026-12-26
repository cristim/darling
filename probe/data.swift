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
var a = PaperMarkup(bounds: box); a.append(contentsOf: drawing)
for (name, m) in [("empty", PaperMarkup(bounds: box)), ("drawing", a)] {
	do {
		let d = try await m.dataRepresentation(), d2 = try await m.dataRepresentation()
		print(name, "bytes", d.count, "again the same", d == d2)
		let back = try PaperMarkup(dataRepresentation: d)
		print(name, "back: equal", back == m, back.bounds, back.contentsRenderFrame)
		do { _ = try PaperMarkup(dataRepresentation: d.prefix(d.count / 2)); print(name, "half accepted") } catch { print(name, "half:", type(of: error), (error as NSError).domain, (error as NSError).code) }
	} catch { print(name, "error", error) }
}
for d in [Data(), Data([1, 2, 3]), drawing.dataRepresentation()] {
	do { let m = try PaperMarkup(dataRepresentation: d); print("bytes", d.count, "accepted", m.bounds, m.contentsRenderFrame) } catch { print("bytes", d.count, "error", type(of: error), (error as NSError).domain, (error as NSError).code) }
}
print("text of empty", await PaperMarkup(bounds: box).indexableContent ?? "nil"); print("text of drawing", await a.indexableContent ?? "nil")
