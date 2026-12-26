// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

// Covers the QUIRK in src/frameworks/PaperKit/src/PaperViewController.swift: every file that exists gets a child that fills
// the view, and a missing one gets none. The expected values were measured on macOS 26.7.3.

import AppKit
import PaperKit

setvbuf(stdout, nil, _IONBF, 0)
var failures = 0
func check(_ condition: Bool, _ what: String) {
	print(condition ? "ok:" : "FAIL:", what)
	if !condition { failures += 1 }
}

let folder = FileManager.default.temporaryDirectory.appendingPathComponent("paperkit_view-\(getpid())")
try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let picture = folder.appendingPathComponent("a.png"), text = folder.appendingPathComponent("a.txt")
// A red PNG of 20 x 10.
try! Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAABQAAAAKCAIAAAA7N+mxAAAAFUlEQVR42mP4z8BANmIY1TyqmRACADFExzlExWpRAAAAAElFTkSuQmCC")!.write(to: picture)
try! Data("hello".utf8).write(to: text)

let controller = PaperViewController(nibName: nil, bundle: nil)
check(controller.view.frame == NSRect(x: 0, y: 0, width: 100, height: 100) && controller.view.subviews.isEmpty, "an empty view of 100 x 100")
for (name, url, count) in [("missing file", folder.appendingPathComponent("none"), 0), ("picture", picture, 1), ("text", text, 1)] {
	for readOnly in [true, false] {
		let fresh = PaperViewController(nibName: nil, bundle: nil)
		fresh.view.setFrameSize(NSSize(width: 400, height: 300))
		fresh.display(url, readOnly: readOnly)
		RunLoop.main.run(until: Date().addingTimeInterval(1))
		check(fresh.children.count == count && fresh.view.subviews.count == count, "\(name), readOnly \(readOnly): \(count) child")
		if count == 1 { check(fresh.view.subviews.first?.frame == fresh.view.bounds, "\(name): the child fills the view") }
	}
}
try? FileManager.default.removeItem(at: folder)
print(failures == 0 ? "PASS: paperkit_view" : "FAIL: \(failures) checks")
exit(failures == 0 ? 0 : 1)
