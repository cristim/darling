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
var a = PaperMarkup(bounds: box); a.append(contentsOf: drawing)
func show(_ name: String, _ frame: CGRect, _ options: RenderingOptions, _ m: PaperMarkup) async {
	let c = CGContext(data: nil, width: 300, height: 200, bitsPerComponent: 8, bytesPerRow: 1200, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
	print(name, "start"); await m.draw(in: c, frame: frame, options: options)
	let p = c.data!.assumingMemoryBound(to: UInt8.self); var x0 = 999, x1 = -1, y0 = 999, y1 = -1, sum = [0, 0, 0, 0], n = 0
	for y in 0..<200 { for x in 0..<300 where p[y * 1200 + x * 4 + 3] > 8 { n += 1; x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y); for k in 0..<4 { sum[k] += Int(p[y * 1200 + x * 4 + k]) } } }
	print(name, "pixels", n, n == 0 ? "" : "x \(x0)...\(x1) row \(y0)...\(y1) mean \(sum.map { $0 / n })")
}
let light = RenderingOptions(darkUserInterfaceStyle: false, layoutRightToLeft: false), dark = RenderingOptions(darkUserInterfaceStyle: true, layoutRightToLeft: false)
await show("empty", box, light, PaperMarkup(bounds: box))
await show("light", box, light, a)
await show("dark", box, dark, a)
await show("right to left", box, RenderingOptions(darkUserInterfaceStyle: false, layoutRightToLeft: true), a)
await show("half size", CGRect(x: 0, y: 0, width: 150, height: 100), light, a)
await show("moved", CGRect(x: 100, y: 50, width: 150, height: 100), light, a)
await show("stretched", CGRect(x: 0, y: 0, width: 300, height: 100), light, a)
}
