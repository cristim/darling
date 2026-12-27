// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// Draws the strokes of a document. The texture of an ink is left out.

import CoreGraphics
import Foundation
import PencilKit
import UIKit

extension PKStroke {
	/// Fills the area that the tip passes over. It is one path, so that a color which is not opaque does not add up where
	/// parts of the stroke meet.
	func draw(in context: CGContext, dark: Bool) {
		guard !path.isEmpty else { return }
		context.saveGState()
		defer { context.restoreGState() }
		context.concatenate(transform)
		if let mask {
			context.addPath(mask.cgPath)
			context.clip(using: mask.usesEvenOddFillRule ? .evenOdd : .winding)
		}
		CGContextSetFillColorWithColor(context, (dark ? ink.color.inDarkStyle : ink.color).cgColor)
		var last: [CGPoint]?
		for point in path.interpolatedPoints(by: .parametricStep(0.125)) {
			let tip = ink.inkType.outline(at: point)
			context.add(hullOf: tip + (last ?? []))
			last = tip
		}
		context.fillPath(using: .winding)
	}
}

private extension PKInkingTool.InkType {
	/// The corners of the tip at a point: a rectangle turned by the azimuth for the flat tips, else round.
	///
	/// QUIRK: a stroke is about as wide as its render bounds without their margin, so the size counts twice, and the height of
	/// a point reaches along x. Evidence: black-box observation with the public API on macOS 26.7.3 (tier 2), for the sizes 4,
	/// 10 and 20 with azimuth 0; soft inks differ by up to two pixels. Test: tests/src/paperkit_markup.swift.
	func outline(at point: PKStrokePoint) -> [CGPoint] {
		let width = point.size.width, height = point.size.height, at = point.location
		let along, across: CGFloat
		switch self {
		case .marker: (along, across) = (0.75 * height, 0.28 * width)
		case .fountainPen: (along, across) = (abs(height - 1.8), abs(width - 1.8) / 4)
		case .reed: (along, across) = (height, 0.12 * width)
		case .pen, .monoline: return round(at, abs(height - 1.8), abs(width - 1.8))
		default: return round(at, 0.9 * height, 0.9 * width)
		}
		let c = cos(point.azimuth), s = sin(point.azimuth)
		return [(along, across), (-along, across), (-along, -across), (along, -across)].map {
			CGPoint(x: at.x + $0.0 * c - $0.1 * s, y: at.y + $0.0 * s + $0.1 * c)
		}
	}

	private func round(_ at: CGPoint, _ x: CGFloat, _ y: CGFloat) -> [CGPoint] {
		(0..<24).map { i in
			let angle = CGFloat(i) * .pi / 12
			return CGPoint(x: at.x + x * cos(angle), y: at.y + y * sin(angle))
		}
	}
}

private extension CGContext {
	/// Adds the smallest polygon without dents around the points, always in the same direction, so that polygons add up.
	func add(hullOf points: [CGPoint]) {
		let sorted = points.sorted { ($0.x, $0.y) < ($1.x, $1.y) }
		func chain(_ points: some Sequence<CGPoint>) -> [CGPoint] {
			var hull: [CGPoint] = []
			for p in points {
				while hull.count > 1 {
					let a = hull[hull.count - 2], b = hull[hull.count - 1]
					if (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x) > 0 { break }
					hull.removeLast()
				}
				hull.append(p)
			}
			return hull.dropLast()
		}
		let hull = chain(sorted) + chain(sorted.reversed())
		guard hull.count > 2 else { return }
		move(to: hull[0])
		for p in hull.dropFirst() { addLine(to: p) }
		CGContextClosePath(self)
	}
}

private extension UIColor {
	/// The same hue with the opposite lightness, which gives the measured colors: black and white change places, red stays.
	var inDarkStyle: UIColor {
		var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
		guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return self }
		let shift = 1 - max(red, green, blue) - min(red, green, blue)
		return UIColor(red: red + shift, green: green + shift, blue: blue + shift, alpha: alpha)
	}
}
