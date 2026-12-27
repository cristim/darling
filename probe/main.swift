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

func line(_ x: CGFloat, _ y: CGFloat) -> PKDrawing {
	let points = [0, 1, 2, 3].map { (i: CGFloat) -> PKStrokePoint in
		PKStrokePoint(location: CGPoint(x: x + i * 100 / 3, y: y), timeOffset: Double(i) * 0.1, size: CGSize(width: 10, height: 10), opacity: 1, force: 1, azimuth: 0, altitude: 1)
	}
	return PKDrawing(strokes: [PKStroke(ink: PKInk(.pen, color: .red), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSinceReferenceDate: 0)))])
}

@MainActor final class Watcher: NSObject, @MainActor PaperMarkupViewController.Delegate {
	var markups = 0, frames: [CGRect] = []
	func paperMarkupViewControllerDidChangeMarkup(_ controller: PaperMarkupViewController) { markups += 1 }
	func paperMarkupViewControllerDidChangeSelection(_ controller: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidBeginDrawing(_ controller: PaperMarkupViewController) {}
	func paperMarkupViewControllerDidChangeContentVisibleFrame(_ controller: PaperMarkupViewController) { frames.append(controller.contentVisibleFrame) }
}

let page = CGRect(x: 0, y: 0, width: 300, height: 200)
@MainActor func values() async {
	func f(_ m: PaperMarkup) -> CGRect { m.contentsRenderFrame }
	var a = PaperMarkup(bounds: page); a.append(contentsOf: line(50, 50))
	var other = PaperMarkup(bounds: page); other.append(contentsOf: line(50, 50))
	print("a", f(a), "drawing", line(50, 50).bounds)
	var b = a; b.transformContent(CGAffineTransform(translationX: 400, y: 0)); print("moved copy", f(b))
	var c = b; c.append(contentsOf: a); print("moved copy + original", f(c))
	c = b; c.append(contentsOf: other); print("moved copy + independent", f(c))
	c = a; c.append(contentsOf: b); print("original + moved copy", f(c))
	c = other; c.append(contentsOf: b); print("independent + moved copy", f(c))
	c = a; c.append(contentsOf: a); c.transformContent(CGAffineTransform(translationX: 0, y: 40)); print("itself twice, moved", f(c))
	var e = PaperMarkup(bounds: page); e.append(contentsOf: a); print("empty + a", f(e)); e.transformContent(CGAffineTransform(translationX: 400, y: 0)); e.append(contentsOf: a); print("moved + a again", f(e))
	do { let r = try PaperMarkup(dataRepresentation: await a.dataRepresentation()); var g = b; g.append(contentsOf: r); print("moved copy + original read back", f(g)) } catch { print(error) }
	let d = line(50, 50); var h = PaperMarkup(bounds: page); h.append(contentsOf: d); h.transformContent(CGAffineTransform(translationX: 400, y: 0)); h.append(contentsOf: d); print("same drawing twice, first moved", f(h))
	for (n, m) in [("empty", PaperMarkup(bounds: page)), ("line", a), ("line again", a), ("independent", other)] { print("text", n, String(reflecting: await m.indexableContent)) }
}
@MainActor func calls() async {
	func editor(_ m: PaperMarkup?, _ load: Bool) -> (PaperMarkupViewController, Watcher) {
		let e = PaperMarkupViewController(markup: m, supportedFeatureSet: .latest), w = Watcher(); e.delegate = w
		if load { e.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400); e.view.layoutIfNeeded() }
		return (e, w)
	}
	var full = PaperMarkup(bounds: page); full.append(contentsOf: line(50, 50))
	let empty = PaperMarkup(bounds: page), bigger = PaperMarkup(bounds: CGRect(x: 0, y: 0, width: 400, height: 300))
	for load in [false, true] {
		for (name, from, to) in [("nil>empty", nil, empty), ("nil>full", nil, full), ("empty>full", empty, full), ("full>empty", full, empty), ("full>full", full, full), ("empty>bigger", empty, bigger), ("full>nil", full, nil), ("nil>nil", nil, nil)] as [(String, PaperMarkup?, PaperMarkup?)] {
			let (e, w) = editor(from, load); let m0 = w.markups, f0 = w.frames.count
			e.markup = to; let m1 = w.markups, f1 = w.frames.count
			try? await Task.sleep(nanoseconds: 300_000_000)
			print("loaded", load, name, "markup calls", m1 - m0, "frame calls", f1 - f0, "later", w.markups - m1, w.frames.count - f1)
		}
		let (e, w) = editor(empty, load); e.markup?.append(contentsOf: line(50, 50)); print("loaded", load, "append in place", w.markups, "frames", w.frames.count)
		e.markup?.append(contentsOf: line(50, 90)); print("  second append", w.markups, "frames", w.frames.count)
		let x = e.markup; e.markup = x; print("  same again", w.markups)
	}
}
await values()
await calls()
print("end"); exit(0)
