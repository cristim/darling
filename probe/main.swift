// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// The document, the editor and the toolbar of the Mac Catalyst PaperKit. It passes with the framework of macOS 26.7.3 too.

import CoreGraphics
import Foundation
import PaperKit
import PencilKit
import UIKit

// Darling's CoreGraphics has no Swift initializer for it.
@_silgen_name("CGBitmapContextCreate")
func bitmapContext(_ data: UnsafeMutableRawPointer?, _ width: Int, _ height: Int, _ bits: Int, _ bytesPerRow: Int, _ space: CGColorSpace, _ info: UInt32) -> CGContext?

var failures = 0
setvbuf(stdout, nil, _IONBF, 0)

typealias Ink = PKInkingTool.InkType
func stroke(_ ink: Ink, _ color: UIColor, _ sizes: [CGFloat], mask: UIBezierPath? = nil, transform: CGAffineTransform = .identity) -> PKStroke {
	let points = sizes.enumerated().map { (i, size) in
		PKStrokePoint(location: CGPoint(x: 50 + CGFloat(i) * 200 / CGFloat(max(sizes.count - 1, 1)), y: 100), timeOffset: Double(i) * 0.1, size: CGSize(width: size, height: size), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKStroke(ink: PKInk(ink, color: color), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)), transform: transform, mask: mask)
}
let page = CGRect(x: 0, y: 0, width: 300, height: 200)
// Draws a document; returns RGBA rows, y up.
@MainActor func pixels(_ m: PaperMarkup, dark: Bool = false, rtl: Bool = false) async -> [UInt8] {
	let memory = UnsafeMutableRawPointer.allocate(byteCount: 240000, alignment: 16); memory.initializeMemory(as: UInt8.self, repeating: 0, count: 240000); defer { memory.deallocate() }
	let c = CGContext(data: memory, width: 300, height: 200, bitsPerComponent: 8, bytesPerRow: 1200, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
	await m.draw(in: c, frame: page, options: RenderingOptions(darkUserInterfaceStyle: dark, layoutRightToLeft: rtl)); c.flush()
	return [UInt8](UnsafeRawBufferPointer(start: memory, count: 240000))
}
func at(_ p: [UInt8], _ x: Int, _ y: Int) -> [UInt8] { let i = (199 - y) * 1200 + x * 4; return Array(p[i..<i + 4]) }
func column(_ p: [UInt8], _ x: Int) -> String { let ys = (0..<200).filter { at(p, x, $0)[3] > 100 }; return ys.isEmpty ? "none" : "\(ys.first!)...\(ys.last!) n=\(ys.count) mid \(at(p, x, (ys.first! + ys.last!) / 2))" }
func row(_ p: [UInt8], _ y: Int) -> String { let xs = (0..<300).filter { at(p, $0, y)[3] > 100 }; return xs.isEmpty ? "none" : "\(xs.first!)...\(xs.last!) n=\(xs.count)" }
func doc(_ s: PKStroke) -> PaperMarkup { var m = PaperMarkup(bounds: page); m.append(contentsOf: PKDrawing(strokes: [s])); return m }

@MainActor func when() async {
	func style(_ s: UIUserInterfaceStyle) { UITraitCollection.current = UITraitCollection(userInterfaceStyle: s) }
	func rgba(_ c: UIColor) -> [CGFloat] { var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0; c.getRed(&r, green: &g, blue: &b, alpha: &a); return [r, g, b, a].map { ($0 * 100).rounded() / 100 } }
	let points = (0..<4).map { PKStrokePoint(location: CGPoint(x: 50 + $0 * 60, y: 100), timeOffset: Double($0) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1) }
	// The style is dark at one step only, or at all but one.
	for steps in ["LLLL", "DLLL", "LDLL", "LLDL", "LLLD", "DDDD"] {
		let s = steps.map { $0 == "D" ? UIUserInterfaceStyle.dark : .light }
		style(s[0]); let ink = PKInk(.pen, color: .label)
		style(s[1]); let stroke = PKStroke(ink: ink, path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))
		style(s[2]); let drawing = PKDrawing(strokes: [stroke])
		style(s[3]); var m = PaperMarkup(bounds: page); m.append(contentsOf: drawing)
		style(.light); let a = await pixels(m), b = await pixels(m, dark: true), inLight = [rgba(ink.color), rgba(stroke.ink.color), rgba(drawing.strokes[0].ink.color)]
		style(.dark); let inDark = [rgba(ink.color), rgba(stroke.ink.color), rgba(drawing.strokes[0].ink.color)]
		style(.light); print("dark at ink, stroke, drawing, append", steps, "| drawn light", at(a, 150, 100), "dark", at(b, 150, 100), "| ink, stroke, drawing colors read in light", inLight, "in dark", inDark)
	}
}
await when()
print("end"); exit(0)
