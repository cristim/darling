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
@MainActor func check(_ condition: Bool, _ what: String) {
	print(condition ? "ok:" : "FAIL:", what)
	if !condition { failures += 1 }
}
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

@MainActor func document() async throws {
	let drawing = line(50, 50), empty = PaperMarkup(bounds: page)
	var a = empty
	check(a == empty && a != PaperMarkup(bounds: page), "only a copy is equal")
	check(a.contentsRenderFrame.isNull, "no content, no frame")
	a.append(contentsOf: drawing)
	check(a != empty && a.contentsRenderFrame == drawing.bounds && a.bounds == page, "a drawing in a document")
	var b = a
	b.bounds = b.bounds
	check(a != b, "any change makes a document different")
	b.append(contentsOf: PaperMarkup(bounds: .null))
	b.transformContent(CGAffineTransform(translationX: 400, y: 0))
	check(abs(b.contentsRenderFrame.minX - a.contentsRenderFrame.minX - 400) < 0.01 && b.bounds == page, "the content moves, not the page")
	let moved = b.contentsRenderFrame
	b.append(contentsOf: a)
	check(b.contentsRenderFrame == moved, "content of a copy is not added again")
	var c = a
	c.append(contentsOf: b)
	check(c.contentsRenderFrame == moved, "the moved one wins")
	var other = PaperMarkup(bounds: page)
	other.append(contentsOf: drawing)
	b.append(contentsOf: other)
	check(b.contentsRenderFrame == moved.union(a.contentsRenderFrame), "one document in another")
	let back = try PaperMarkup(dataRepresentation: await b.dataRepresentation())
	check(back == b && back.contentsRenderFrame == b.contentsRenderFrame && back.bounds == page, "a document survives its data")
	do { _ = try PaperMarkup(dataRepresentation: Data([1, 2, 3])); check(false, "wrong data must throw") } catch { check(true, "wrong data throws") }
	let text = await a.indexableContent
	let none = await empty.indexableContent
	check(text == "\n" && none == "", "a drawing has no text but a line break")

	let memory = UnsafeMutableRawPointer.allocate(byteCount: 300 * 200 * 4, alignment: 16)
	memory.initializeMemory(as: UInt8.self, repeating: 0, count: 300 * 200 * 4)
	defer { memory.deallocate() }
	let context = bitmapContext(memory, 300, 200, 8, 1200, CGColorSpaceCreateDeviceRGB(), CGImageAlphaInfo.premultipliedLast.rawValue)!
	await a.draw(in: context, frame: CGRect(x: 0, y: 0, width: 30, height: 20), options: RenderingOptions(darkUserInterfaceStyle: false, layoutRightToLeft: false))
	let pixels = [UInt8](UnsafeRawBufferPointer(start: memory, count: 300 * 200 * 4))
	func at(_ x: Int, _ y: Int) -> [UInt8] { Array(pixels[((199 - y) * 1200 + x * 4)..<((199 - y) * 1200 + x * 4 + 4)]) } // y up
	check(at(100, 50)[0] > 200 && at(100, 50)[1] < 80 && at(100, 50)[3] > 200, "a red line at its own place")
	check(at(100, 100)[3] == 0 && at(20, 50)[3] == 0, "nothing beside it")
}

@MainActor func controllers() {
	let drawing = line(50, 50)
	var a = PaperMarkup(bounds: page)
	a.append(contentsOf: drawing)
	check(PaperMarkupViewController(markup: nil, supportedFeatureSet: .latest).markup == nil, "an editor without a document")
	let editor = PaperMarkupViewController(markup: a, supportedFeatureSet: .latest), watcher = Watcher()
	check(!editor.isViewLoaded && editor.markup == a && editor.isEditable && editor.contentView == nil, "a new editor")
	check(editor.directTouchMode == .selection && editor.zoomRange == 1...1, "its touch mode and zoom")
	editor.delegate = watcher
	editor.view.frame = CGRect(x: 0, y: 0, width: 600, height: 400)
	editor.view.layoutIfNeeded()
	check(editor.contentVisibleFrame == CGRect(x: -150, y: -100, width: 600, height: 400), "the page is in the middle")
	check(watcher.frames.last == editor.contentVisibleFrame && watcher.markups == 0, "the delegate hears of the frame")
	// macOS may call a second time when the change makes it lay out the page.
	editor.markup = PaperMarkup(bounds: page)
	let first = watcher.markups
	editor.markup?.append(contentsOf: drawing)
	check(first >= 1 && watcher.markups > first && editor.markup != a, "and of every new document")
	editor.zoomRange = 0.5...4
	editor.setContentVisibleFrame(CGRect(x: 0, y: 0, width: 150, height: 100), animated: false)
	check(editor.contentVisibleFrame == CGRect(x: 0, y: 0, width: 150, height: 100), "a part of the page")
	let behind = UIView(frame: page)
	editor.contentView = behind
	check(editor.contentView === behind && behind.superview != nil && behind.frame == page, "a view behind the document")
	let before = watcher.markups
	editor.markup = nil
	check(editor.markup == nil && watcher.markups > before, "the document can go away")

	let toolbar = MarkupToolbarViewController(supportedFeatureSet: .latest)
	check(toolbar.selectedIndirectPointerTouchMode == .selection && toolbar.delegate == nil, "a new toolbar")
	toolbar.delegate = editor as? any MarkupToolbarViewController.Delegate
	check(toolbar.delegate != nil && FeatureSet.latest == FeatureSet.latest, "the editor can be the delegate of the toolbar")
}

do { try await document() } catch { check(false, "document: \(error)") }
controllers()
print(failures == 0 ? "PASS: paperkit_markup" : "FAIL: \(failures) checks")
exit(failures == 0 ? 0 : 1)
