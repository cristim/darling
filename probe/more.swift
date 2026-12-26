import CoreGraphics
import Foundation
import PaperKit
import PencilKit
import UIKit
func stroke(_ x: CGFloat, _ y: CGFloat, _ length: CGFloat = 100) -> PKStroke {
	let points = [0, 1, 2, 3].map { (i: CGFloat) -> PKStrokePoint in
		PKStrokePoint(location: CGPoint(x: x + i * length / 3, y: y), timeOffset: Double(i) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))
}
let drawing = PKDrawing(strokes: [stroke(50, 50)])
let box = CGRect(x: 0, y: 0, width: 300, height: 200)
@MainActor func test() async {
var a = PaperMarkup(bounds: box); a.append(contentsOf: drawing); let before = a
a.bounds = a.bounds; print("same bounds set: equal", a == before)
a = before; a.append(contentsOf: PaperMarkup(bounds: box)); print("empty document appended: equal", a == before, a.contentsRenderFrame)
a = before; a.transformContent(CGAffineTransform(rotationAngle: .pi / 2)); print("turned", a.contentsRenderFrame)
a = before; a.append(contentsOf: drawing); print("the same drawing twice", a.contentsRenderFrame)
var x = PaperMarkup(bounds: CGRect(x: 5, y: 5, width: 0, height: -10)); print("odd bounds", x.bounds); x.bounds = .null; print("null bounds", x.bounds)
}
