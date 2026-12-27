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
@MainActor func removal() async {
	final class Log: NSObject, @MainActor PaperMarkupViewController.Delegate {
		func paperMarkupViewControllerDidChangeMarkup(_ c: PaperMarkupViewController) {}
		func paperMarkupViewControllerDidChangeSelection(_ c: PaperMarkupViewController) {}
		func paperMarkupViewControllerDidBeginDrawing(_ c: PaperMarkupViewController) {}
		func paperMarkupViewControllerDidChangeContentVisibleFrame(_ c: PaperMarkupViewController) { print("      delegate", c.contentVisibleFrame) }
	}
	let w = Log()
	func settle(_ e: PaperMarkupViewController, _ ms: UInt64 = 300) async { e.view.layoutIfNeeded(); try? await Task.sleep(nanoseconds: ms * 1_000_000) }
	for content in ["none", "before", "after"] { for part in [CGRect(x: 0, y: 0, width: 150, height: 100), CGRect(x: 100, y: 60, width: 150, height: 100), CGRect(x: 0, y: 0, width: 9000, height: 9000)] { for wait in [false, true] {
		let e = PaperMarkupViewController(markup: PaperMarkup(bounds: page), supportedFeatureSet: .latest); e.delegate = w; e.zoomRange = 0.5...4
		e.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); await settle(e)
		if content == "before" { e.contentView = UIView(frame: page); await settle(e) }
		print("content", content, "part", part, "wait", wait); e.setContentVisibleFrame(part, animated: false); if wait { await settle(e) }
		if content == "after" { e.contentView = UIView(frame: page); if wait { await settle(e) } }
		e.markup = nil; print("   nil at once", e.contentVisibleFrame); await settle(e); print("   settled", e.contentVisibleFrame); await settle(e, 1000); print("   after a second", e.contentVisibleFrame)
		e.view.setNeedsLayout(); await settle(e); print("   after another layout", e.contentVisibleFrame)
		e.setContentVisibleFrame(CGRect(x: 10, y: 10, width: 300, height: 200), animated: false); await settle(e); print("   set without a document", e.contentVisibleFrame)
		e.markup = PaperMarkup(bounds: page); await settle(e); print("   new document", e.contentVisibleFrame)
	} } }
}
await removal()
print("end"); exit(0)
