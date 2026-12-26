// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import AppKit
import Foundation

/// Shows a file. Not part of PaperKit's public API.
///
/// QUIRK: a file that exists gets a child view controller whose view fills this one, even if it is no picture; a missing file
/// gets none, and nothing is reported. Evidence: black-box observation of `display(_:readOnly:)` on macOS 26.7.3 (tier 2).
/// Test: tests/src/paperkit_view.swift.
///
/// Darling draws pictures and the first page of a PDF. It has no markup tools, so `readOnly` changes nothing.
open class PaperViewController: NSViewController {
	open override func loadView() {
		view = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
	}

	open func display(_ url: URL, readOnly: Bool) {
		for child in children {
			child.view.removeFromSuperview()
			child.removeFromParent()
		}
		guard let data = try? Data(contentsOf: url) else { return }

		let imageView = NSImageView(frame: view.bounds)
		imageView.imageScaling = .scaleProportionallyUpOrDown
		imageView.image = NSImage(data: data)
		imageView.autoresizingMask = [.width, .height]
		let page = NSViewController(nibName: nil, bundle: nil)
		page.view = imageView
		addChild(page)
		view.addSubview(imageView)
	}
}
