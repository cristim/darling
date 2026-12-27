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

@MainActor final class Watcher: NSObject, @MainActor PaperMarkupViewController.Delegate {
	var selections = 0
	func paperMarkupViewControllerDidChangeMarkup(_ c: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidChangeSelection(_ c: PaperMarkupViewController) { selections += 1 }
	func paperMarkupViewControllerDidBeginDrawing(_ c: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidChangeContentVisibleFrame(_ c: PaperMarkupViewController) {}
}
@MainActor func more() async {
	let w = Watcher()
	func settle(_ e: PaperMarkupViewController) async { e.view.layoutIfNeeded(); try? await Task.sleep(nanoseconds: 300_000_000) }
	func editor(_ bounds: CGRect = page, _ part: CGRect? = CGRect(x: 0, y: 0, width: 150, height: 100)) async -> PaperMarkupViewController {
		let e = PaperMarkupViewController(markup: PaperMarkup(bounds: bounds), supportedFeatureSet: .latest); e.delegate = w; e.zoomRange = 0.5...4
		e.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); await settle(e)
		if let part { e.setContentVisibleFrame(part, animated: false) }
		return e
	}
	let large = CGRect(x: 0, y: 0, width: 2000, height: 1000)
	for content in [false, true] {
		for part in [CGRect(x: 0, y: 0, width: 150, height: 100), CGRect(x: 100, y: 60, width: 150, height: 100)] {
			let e = await editor(page, part); if content { e.contentView = UIView(frame: page) }
			await settle(e); print("content", content, "part", e.contentVisibleFrame)
			e.markup = PaperMarkup(bounds: page); await settle(e); print("  same size document", e.contentVisibleFrame)
			e.markup = PaperMarkup(bounds: large); print("  larger document at once", e.contentVisibleFrame); await settle(e); print("  settled", e.contentVisibleFrame)
			e.markup = nil; print("  nil at once", e.contentVisibleFrame); await settle(e); print("  settled", e.contentVisibleFrame)
			e.markup = PaperMarkup(bounds: page); print("  document after nil at once", e.contentVisibleFrame); await settle(e); print("  settled", e.contentVisibleFrame)
		}
	}
	for part in [CGRect(x: 1000, y: 1000, width: 150, height: 100), CGRect(x: 100, y: 60, width: 150, height: 100), CGRect(x: 0, y: 0, width: 9000, height: 9000)] {
		let e = await editor(page, part); await settle(e); print("before", e.contentVisibleFrame)
		e.view.frame.size = CGSize(width: 300, height: 200); await settle(e); print("  smaller view", e.contentVisibleFrame)
		e.view.frame.size = CGSize(width: 600, height: 400); await settle(e); print("  larger again", e.contentVisibleFrame)
	}
	for bounds in [large, CGRect(x: 50, y: 70, width: 2000, height: 1000), CGRect(x: 50, y: 70, width: 300, height: 200)] { let e = await editor(bounds, nil); await settle(e); print("first frame of page", bounds, e.contentVisibleFrame) }
	let s = await editor(); print("selected equal to itself", s.selectedMarkup == s.selectedMarkup); w.selections = 0; s.selectedMarkup = PaperMarkup(bounds: page); print("selection calls", w.selections); await settle(s); print("  settled", w.selections)
}
@MainActor func colors() async {
	let even: [CGFloat] = [10, 10, 10, 10, 10], label = doc(stroke(.pen, .label, even))
	for style in [UIUserInterfaceStyle.light, .dark] { for dark in [false, true] {
		var p: [UInt8] = []
		UITraitCollection(userInterfaceStyle: style).performAsCurrent { p = [] }
		UITraitCollection.current = UITraitCollection(userInterfaceStyle: style); p = await pixels(label, dark: dark)
		print("label, current", style.rawValue, "dark", dark, at(p, 150, 100)) } }
	UITraitCollection.current = UITraitCollection(userInterfaceStyle: .light)
	for (n, c) in [("blue", UIColor(red: 0, green: 0, blue: 1, alpha: 1)), ("green", UIColor(red: 0, green: 0.5, blue: 0, alpha: 1)), ("gray", UIColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1)), ("brown", UIColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 1)), ("half black", UIColor(red: 0, green: 0, blue: 0, alpha: 0.5))] { print("dark", n, at(await pixels(doc(stroke(.pen, c, even)), dark: true), 150, 100)) }
	for size in [0.5, 1, 1.5, 1.8, 2, 2.5, 3] as [CGFloat] { let p = await pixels(doc(stroke(.pen, .red, [size, size, size, size]))); print("thin pen", size, (90..<111).map { at(p, 150, $0)[3] }.filter { $0 > 0 }) }
	var points: [PKStrokePoint] = []; for i in 0..<5 { points.append(PKStrokePoint(location: CGPoint(x: 50 + i * 50, y: 100), timeOffset: Double(i) * 0.1, size: CGSize(width: 6, height: 20), opacity: 1, force: 1, azimuth: 0, altitude: 1)) }
	let p = await pixels(doc(PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date())))); print("width 6 height 20 col", column(p, 150), "row", row(p, 100))
}
await more()
await colors()
print("end"); exit(0)
