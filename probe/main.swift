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

@MainActor func drawing() async {
	let even: [CGFloat] = [10, 10, 10, 10, 10]
	for (n, c) in [("black", UIColor.black), ("white", .white), ("red", .red), ("label", .label)] { for dark in [false, true] { for rtl in [false, true] {
		let p = await pixels(doc(stroke(.pen, c, even)), dark: dark, rtl: rtl); print(n, "dark", dark, "rtl", rtl, at(p, 150, 100), at(p, 5, 5)) } } }
	for (n, ink) in [("pen", Ink.pen), ("pencil", .pencil), ("marker", .marker), ("monoline", .monoline), ("fountainPen", .fountainPen), ("watercolor", .watercolor), ("crayon", .crayon), ("reed", .reed)] { for size in [4, 10, 20] as [CGFloat] {
		let s = stroke(ink, .red, [size, size, size, size, size]), p = await pixels(doc(s))
		print(n, size, "bounds", s.renderBounds, "col", column(p, 150), "row", row(p, 100)) } }
	let grow = await pixels(doc(stroke(.pen, .red, [4, 8, 12, 16, 20]))); print("growing pen", [60, 100, 150, 200, 240].map { column(grow, $0) })
	print("one point", row(await pixels(doc(stroke(.pen, .red, [10]))), 100))
	let mask = UIBezierPath(rect: CGRect(x: 100, y: 0, width: 50, height: 200)), move = CGAffineTransform(translationX: 40, y: 0)
	print("mask", row(await pixels(doc(stroke(.pen, .red, even, mask: mask))), 100))
	print("mask, stroke with transform", row(await pixels(doc(stroke(.pen, .red, even, mask: mask, transform: move))), 100))
	var moved = doc(stroke(.pen, .red, even, mask: mask)); moved.transformContent(move); print("mask, moved document", row(await pixels(moved), 100))
}
@MainActor final class Watcher: NSObject, @MainActor PaperMarkupViewController.Delegate, @MainActor MarkupToolbarViewController.Delegate {
	var selections = 0, modes = 0
	func paperMarkupViewControllerDidChangeMarkup(_ c: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidChangeSelection(_ c: PaperMarkupViewController) { selections += 1 }
	func paperMarkupViewControllerDidBeginDrawing(_ c: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidChangeContentVisibleFrame(_ c: PaperMarkupViewController) {}
	func markupToolbarViewControllerSelectedDrawingToolChanged(_ t: MarkupToolbarViewController) { print("  tool changed") }
	func markupToolbarViewControllerSelectedIndirectPointerTouchModeChanged(_ t: MarkupToolbarViewController) { modes += 1 }
}
@MainActor func controllers() async {
	let w = Watcher()
	func editor(_ size: CGSize? = CGSize(width: 600, height: 400)) -> PaperMarkupViewController {
		let e = PaperMarkupViewController(markup: PaperMarkup(bounds: page), supportedFeatureSet: .latest); e.delegate = w; e.zoomRange = 0.5...4
		if let size { e.view.frame = CGRect(origin: .zero, size: size); e.view.layoutIfNeeded() }
		return e
	}
	let e = editor()
	for f in [CGRect(x: 0, y: 0, width: 150, height: 200), CGRect(x: 100, y: 50, width: 10, height: 10), CGRect(x: 0, y: 0, width: 9000, height: 9000), CGRect(x: 1000, y: 1000, width: 150, height: 100), CGRect(x: 0, y: 0, width: 300, height: 100), .zero, .null] {
		e.setContentVisibleFrame(f, animated: false); print("set", f, "->", e.contentVisibleFrame) }
	e.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false)
	e.markup = nil; print("nil after zoom", e.contentVisibleFrame); e.markup = PaperMarkup(bounds: page); print("new document after nil", e.contentVisibleFrame)
	e.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false); e.markup = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 400, height: 300)); print("other document after zoom", e.contentVisibleFrame)
	let early = editor(nil); early.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false); early.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); early.view.layoutIfNeeded(); print("set before layout", early.contentVisibleFrame)
	let small = editor(); small.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false); small.view.frame.size = CGSize(width: 300, height: 200); small.view.layoutIfNeeded(); print("view made smaller", small.contentVisibleFrame)
	let s = editor(); w.selections = 0; print("selected", s.selectedMarkup.bounds, s.selectedMarkup.contentsRenderFrame, "calls", w.selections)
	let t = MarkupToolbarViewController(supportedFeatureSet: .latest); t.delegate = w
	t.selectedIndirectPointerTouchMode = .drawing; print("mode calls", w.modes); t.selectedIndirectPointerTouchMode = .drawing; print("same mode", w.modes); t.selectedIndirectPointerTouchMode = .selection; print("back", w.modes)
	let u = MarkupToolbarViewController(supportedFeatureSet: .latest), v = editor(); u.delegate = v as? any MarkupToolbarViewController.Delegate; u.selectedIndirectPointerTouchMode = .drawing; print("editor after toolbar mode", v.directTouchMode, "editable", v.isEditable)
	let a = UIView(frame: page), other = UIView(frame: page); v.contentView = a; other.addSubview(a); v.contentView = nil; print("taken view stays", a.superview === other)
}
await drawing()
await controllers()
print("end"); exit(0)
