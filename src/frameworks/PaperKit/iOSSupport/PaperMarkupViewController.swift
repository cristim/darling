// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// The editor of PaperKit. It shows a document; Darling has no tools to change it by hand.

import CoreGraphics
import Foundation
import PencilKit
import UIKit

public class PaperMarkupViewController: UIViewController {
	public enum TouchMode: Hashable, Sendable {
		case selection
		case drawing
	}

	public protocol Delegate: AnyObject {
		func paperMarkupViewControllerDidChangeMarkup(_ paperMarkupViewController: PaperMarkupViewController)
		func paperMarkupViewControllerDidChangeSelection(_ paperMarkupViewController: PaperMarkupViewController)
		func paperMarkupViewControllerDidBeginDrawing(_ paperMarkupViewController: PaperMarkupViewController)
		func paperMarkupViewControllerDidChangeContentVisibleFrame(_ paperMarkupViewController: PaperMarkupViewController)
	}

	public weak var delegate: Delegate?
	public let supportedFeatureSet: FeatureSet
	public var isEditable = true
	public var directTouchMode = TouchMode.selection
	public weak var rulerHostView: UIView?

	/// The delegate hears of every new document, also when the application sets it.
	public var markup: PaperMarkup? {
		didSet {
			delegate?.paperMarkupViewControllerDidChangeMarkup(self)
			showDocument()
		}
	}

	/// What is selected. Nothing can be selected by hand.
	public var selectedMarkup = PaperMarkup(bounds: .null) {
		didSet { delegate?.paperMarkupViewControllerDidChangeSelection(self) }
	}

	public var zoomRange: ClosedRange<CGFloat> = 1...1

	/// A view behind the document, for example a picture. It keeps its frame.
	public var contentView: UIView? {
		didSet {
			if oldValue !== contentView { oldValue?.removeFromSuperview() }
			if let contentView { canvas.insertSubview(contentView, at: 0) }
		}
	}

	private let canvas = UIView(frame: .zero)
	private let picture = MarkupView(frame: .zero)
	/// The place of the document in the middle of the view, and the zoom.
	private var center: CGPoint?
	private var zoom: CGFloat = 1
	private var reportedFrame: CGRect?

	public init(markup: PaperMarkup?, supportedFeatureSet: FeatureSet) {
		self.supportedFeatureSet = supportedFeatureSet
		self.markup = markup
		super.init(nibName: nil, bundle: nil)
	}

	public required init?(coder: NSCoder) {
		supportedFeatureSet = .latest
		super.init(coder: coder)
	}

	public override func viewDidLoad() {
		super.viewDidLoad()
		view.addSubview(canvas)
		canvas.addSubview(picture)
		showDocument()
	}

	public override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		showDocument()
	}

	/// The part of the document that the view shows, in the coordinates of the document.
	///
	/// QUIRK: without a document it is the view itself, else the page is in the middle, also when it is smaller than the view.
	/// Evidence: black-box observation with the public API on macOS 26.7.3 (tier 2). Test: tests/src/paperkit_controllers.swift.
	public var contentVisibleFrame: CGRect {
		let size = view.bounds.size
		guard let page = markup?.bounds, !page.isNull else { return CGRect(origin: .zero, size: size) }
		let middle = center ?? CGPoint(x: page.midX, y: page.midY)
		let shown = CGSize(width: size.width / zoom, height: size.height / zoom)
		return CGRect(x: middle.x - shown.width / 2, y: middle.y - shown.height / 2, width: shown.width, height: shown.height)
	}

	/// Shows this part of the document, as large as the range of the zoom allows. It is not animated.
	public func setContentVisibleFrame(_ frame: CGRect, animated: Bool) {
		guard frame.width > 0, frame.height > 0, !frame.isInfinite else { return }
		let size = view.bounds.size
		zoom = min(max(min(size.width / frame.width, size.height / frame.height), zoomRange.lowerBound), zoomRange.upperBound)
		if !(zoom > 0) { zoom = 1 }
		center = CGPoint(x: frame.midX, y: frame.midY)
		showDocument()
	}

	private func showDocument() {
		guard isViewLoaded else { return }
		let frame = contentVisibleFrame
		canvas.transform = CGAffineTransform(scaleX: zoom, y: zoom)
		canvas.center = CGPoint(x: -frame.minX * zoom, y: -frame.minY * zoom)
		picture.markup = markup
		if frame != reportedFrame {
			reportedFrame = frame
			delegate?.paperMarkupViewControllerDidChangeContentVisibleFrame(self)
		}
	}
}

/// Draws a document at its own coordinates.
final class MarkupView: UIView {
	private var origin = CGPoint.zero
	var markup: PaperMarkup? {
		didSet {
			guard markup != oldValue else { return }
			let area = markup?.contentsRenderFrame ?? .null
			frame = area.isNull ? .zero : area
			origin = frame.origin
			isOpaque = false
			backgroundColor = nil
			isUserInteractionEnabled = false
			setNeedsDisplay()
		}
	}

	override func draw(_ rect: CGRect) {
		guard let context = UIGraphicsGetCurrentContext()?.takeUnretainedValue(), let markup else { return }
		context.translateBy(x: -origin.x, y: -origin.y)
		markup.drawNow(in: context)
	}
}
