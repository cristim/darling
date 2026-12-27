// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// The markup document of PaperKit: a page with drawings on it.

import CoreGraphics
import Foundation
import PencilKit
import UIKit

/// The kinds of content that an editor offers. Darling has drawings only, so there is nothing to choose.
public struct FeatureSet: Equatable, Sendable {
	public static var latest: FeatureSet { FeatureSet() }
}

public struct RenderingOptions: Sendable {
	public var darkUserInterfaceStyle: Bool
	public var layoutRightToLeft: Bool

	public init(darkUserInterfaceStyle: Bool = false, layoutRightToLeft: Bool = false) {
		self.darkUserInterfaceStyle = darkUserInterfaceStyle
		self.layoutRightToLeft = layoutRightToLeft
	}
}

public struct PaperMarkup: Equatable, @unchecked Sendable {
	/// A drawing in the document. Copies of the document share its identity; `revision` counts its changes.
	private struct Item {
		var id = UUID()
		var revision = 0
		var drawing: PKDrawing
	}

	private var page: CGRect
	private var items: [Item]
	/// New with every change.
	private var version = UUID()

	public init(bounds: CGRect) {
		page = bounds
		items = []
	}

	/// QUIRK: every change makes a document unequal to its earlier copies, even one without effect. Only an untouched copy and
	/// what is read from its data are equal. Evidence: black-box observation with the public API on macOS 26.7.3 (tier 2).
	/// Test: tests/src/paperkit_markup.swift.
	public static func == (a: PaperMarkup, b: PaperMarkup) -> Bool { a.version == b.version }

	/// The page. It does not limit the content.
	public var bounds: CGRect {
		get { page }
		set {
			page = newValue
			version = UUID()
		}
	}

	/// The area that the content covers, also outside the page, or `CGRect.null`.
	public var contentsRenderFrame: CGRect { items.reduce(.null) { $0.union($1.drawing.bounds) } }

	/// The text to search for. Drawings have none.
	///
	/// QUIRK: with a drawing it is a line break, without content it is empty. Evidence: black-box observation with the public
	/// API on macOS 26.7.3 (tier 2). Test: tests/src/paperkit_markup.swift.
	public var indexableContent: String? { get async { items.isEmpty ? "" : "\n" } }

	public mutating func append(contentsOf drawing: PKDrawing) {
		if !drawing.strokes.isEmpty { items.append(Item(drawing: drawing)) }
		version = UUID()
	}

	/// Adds the content of the other document at the same place. The page stays as it is.
	///
	/// QUIRK: content that both documents have, because one began as a copy of the other, is not added again. If it was moved in
	/// one of them, the moved one stays, in both directions. Evidence: black-box observation with the public API on macOS 26.7.3
	/// (tier 2); which one stays if both were moved is not measured. Test: tests/src/paperkit_markup.swift.
	public mutating func append(contentsOf other: PaperMarkup) {
		var places = Dictionary(uniqueKeysWithValues: items.enumerated().map { ($1.id, $0) })
		for item in other.items {
			if let place = places[item.id] {
				if item.revision > items[place].revision { items[place] = item }
			} else {
				places[item.id] = items.count
				items.append(item)
			}
		}
		version = UUID()
	}

	/// Moves the content, not the page.
	public mutating func transformContent(_ transform: CGAffineTransform) {
		for i in items.indices {
			items[i].drawing.transform(using: transform)
			items[i].revision &+= 1
		}
		version = UUID()
	}

	/// QUIRK: the content is drawn at its own coordinates; neither the frame nor the options changed the pixels of a drawing.
	/// Evidence: black-box observation with the public API on macOS 26.7.3 (tier 2). Test: tests/src/paperkit_markup.swift.
	public func draw(in context: CGContext, frame: CGRect, options: RenderingOptions = RenderingOptions()) async {
		drawNow(in: context)
	}

	func drawNow(in context: CGContext) {
		for item in items { for stroke in item.drawing.strokes { stroke.draw(in: context) } }
	}

	// The saved form is Darling's own, a binary property list. The one of macOS is not documented.
	private static let formatKey = "DarlingPaperVersion", format = 1
	private static let largest: CGFloat = 1e12

	public func dataRepresentation() async throws -> Data {
		let saved = [page.origin.x, page.origin.y, page.size.width, page.size.height].map { page.isNull ? Double($0) : Self.limited($0) }
		let plist: [String: Any] = [Self.formatKey: Self.format, "version": version.uuidString, "bounds": saved,
			"drawings": items.map { ["id": $0.id.uuidString, "revision": $0.revision, "data": $0.drawing.dataRepresentation()] as [String: Any] }]
		return try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
	}

	public init(dataRepresentation data: Data) throws {
		guard let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
			plist[Self.formatKey] as? Int == Self.format, let version = (plist["version"] as? String).flatMap(UUID.init(uuidString:)),
			let numbers = plist["bounds"] as? [Double], numbers.count == 4,
			let saved = plist["drawings"] as? [[String: Any]] else { throw CocoaError(.fileReadCorruptFile) }
		page = CGRect(origin: CGPoint(x: numbers[0], y: numbers[1]), size: CGSize(width: numbers[2], height: numbers[3]))
		// Only the null rectangle has infinite numbers.
		guard page.isNull || numbers.allSatisfy({ abs($0) <= Self.largest }) else { throw CocoaError(.fileReadCorruptFile) }
		// Many drawings may name the same bytes in a property list, but each one is read again.
		var left = data.count
		var known = Set<UUID>()
		items = try saved.map {
			guard let id = ($0["id"] as? String).flatMap(UUID.init(uuidString:)), known.insert(id).inserted,
				let revision = $0["revision"] as? Int, revision >= 0, revision < Int.max / 2,
				let drawing = $0["data"] as? Data, drawing.count <= left else { throw CocoaError(.fileReadCorruptFile) }
			left -= drawing.count
			return Item(id: id, revision: revision, drawing: try PKDrawing(data: drawing))
		}
		self.version = version
	}

	private static func limited(_ value: CGFloat) -> Double {
		if value.isNaN { return 0 }
		return Double(min(max(value, -largest), largest))
	}
}

extension PKStroke {
	/// A line along the path, as wide as the tip. The texture and the flat tips of some inks are left out.
	func draw(in context: CGContext) {
		guard !path.isEmpty else { return }
		context.saveGState()
		defer { context.restoreGState() }
		context.concatenate(transform)
		if let mask {
			context.addPath(mask.cgPath)
			context.clip(using: mask.usesEvenOddFillRule ? .evenOdd : .winding)
		}
		CGContextSetStrokeColorWithColor(context, ink.color.cgColor)
		CGContextSetLineCap(context, .round)
		CGContextSetLineJoin(context, .round)
		// One line for the whole stroke, so that a color which is not opaque does not add up where parts meet.
		let points = Array(path.interpolatedPoints(by: .parametricStep(0.125)))
		let size = points.map { ($0.size.width + $0.size.height) / 2 }.reduce(0, +) / CGFloat(points.count)
		switch ink.inkType {
		case .pen, .monoline, .fountainPen: CGContextSetLineWidth(context, max(2 * (size - 1.8), 1))
		default: CGContextSetLineWidth(context, max(2 * size, 1))
		}
		context.move(to: points[0].location)
		for point in points.dropFirst() { context.addLine(to: point.location) }
		if points.count == 1 { context.addLine(to: points[0].location) }
		CGContextStrokePath(context)
	}
}
