// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import AppKit
import Foundation

/// The interface in which people create an image.
///
/// Darling has no generative model: `isAvailable` is false, and a controller that is shown anyway says so and can only be
/// cancelled.
@objc @MainActor @preconcurrency
open class ImagePlaygroundViewController: NSViewController {
	@objc(ImageGenerationViewControllerDelegate)
	public protocol Delegate: NSObjectProtocol {
		@MainActor @objc
		func imagePlaygroundViewController(
			_ imagePlaygroundViewController: ImagePlaygroundViewController, didCreateImageAt imageURL: URL)

		@MainActor @objc optional
		func imagePlaygroundViewControllerDidCancel(_ imagePlaygroundViewController: ImagePlaygroundViewController)
	}

	@objc(available)
	nonisolated open class var isAvailable: Bool { false }

	@objc open weak var delegate: (any Delegate)?
	@objc open var sourceImage: NSImage?
	open var concepts: [ImagePlaygroundConcept] = []
	open var allowedGenerationStyles = ImagePlaygroundStyle.all
	open var selectedGenerationStyle = ImagePlaygroundStyle.animation
	open var personalizationPolicy = ImagePlaygroundPersonalizationPolicy.automatic

	public override convenience init() {
		self.init(nibName: nil, bundle: nil)
	}

	open override func loadView() {
		let message = NSTextField(labelWithString: "Creating images is not available in Darling.")
		message.frame = NSRect(x: 20, y: 310, width: 760, height: 20)
		message.alignment = .center
		message.autoresizingMask = [.width, .minYMargin, .maxYMargin]

		let button = NSButton(title: "Cancel", target: self, action: #selector(cancel(_:)))
		button.frame = NSRect(x: 355, y: 262, width: 90, height: 28)
		button.keyEquivalent = "\u{1b}"
		button.autoresizingMask = [.minXMargin, .maxXMargin, .minYMargin, .maxYMargin]

		view = NSView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
		preferredContentSize = view.frame.size
		view.addSubview(message)
		view.addSubview(button)
	}

	/// The delegate dismisses the controller.
	@objc private func cancel(_ sender: Any?) {
		delegate?.imagePlaygroundViewControllerDidCancel?(self)
	}
}
