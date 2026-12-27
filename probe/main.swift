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
@MainActor func edits() async {
	let w = Watcher(), drawing = PKDrawing(strokes: [stroke(.pen, .red, [10, 10, 10])])
	func settle(_ e: PaperMarkupViewController) async { e.view.layoutIfNeeded(); try? await Task.sleep(nanoseconds: 300_000_000) }
	func editor(_ bounds: CGRect = page) async -> PaperMarkupViewController {
		var m = PaperMarkup(bounds: bounds); m.append(contentsOf: drawing)
		let e = PaperMarkupViewController(markup: m, supportedFeatureSet: .latest); e.delegate = w; e.zoomRange = 0.5...4
		e.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); await settle(e)
		e.setContentVisibleFrame(CGRect(x: 100, y: 60, width: 150, height: 100), animated: false); await settle(e)
		return e
	}
	func show(_ name: String, _ change: (PaperMarkupViewController) -> Void) async {
		let e = await editor(), before = e.contentVisibleFrame
		change(e); let once = e.contentVisibleFrame; await settle(e); print(name, "|", before, "| at once", once, "| settled", e.contentVisibleFrame, "zoom range", e.zoomRange)
	}
	await show("nothing") { _ in }
	await show("append in place") { $0.markup?.append(contentsOf: drawing) }
	await show("append twice") { $0.markup?.append(contentsOf: drawing); $0.markup?.append(contentsOf: drawing) }
	await show("transform in place") { $0.markup?.transformContent(CGAffineTransform(translationX: 10, y: 0)) }
	await show("edited copy") { var m = $0.markup!; m.append(contentsOf: drawing); $0.markup = m }
	await show("same value") { let m = $0.markup; $0.markup = m }
	await show("same bounds set") { $0.markup?.bounds = page }
	await show("larger bounds") { $0.markup?.bounds = CGRect(x: 0, y: 0, width: 500, height: 400) }
	await show("smaller bounds") { $0.markup?.bounds = CGRect(x: 0, y: 0, width: 120, height: 80) }
	await show("moved bounds") { $0.markup?.bounds = CGRect(x: 50, y: 70, width: 300, height: 200) }
	await show("other document, same bounds, with content") { var m = PaperMarkup(bounds: page); m.append(contentsOf: drawing); $0.markup = m }
	await show("other document, same bounds, empty") { $0.markup = PaperMarkup(bounds: page) }
	let e = await editor(); if let data = try? await e.markup!.dataRepresentation(), let m = try? PaperMarkup(dataRepresentation: data) { e.markup = m; await settle(e); print("read back", e.contentVisibleFrame) }
	let o = await editor(CGRect(x: 50, y: 70, width: 300, height: 200)); print("page at 50 70, part 100 60 150 100:", o.contentVisibleFrame)
	w.selections = 0; var m = PaperMarkup(bounds: page); m.append(contentsOf: drawing); o.selectedMarkup = m; await settle(o); print("selection with content", w.selections, o.selectedMarkup.contentsRenderFrame); o.selectedMarkup = PaperMarkup(bounds: page); await settle(o); print("  and without", w.selections)
}
await edits()
print("end"); exit(0)
