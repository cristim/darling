// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// ContactsUICore: the picture of a contact, and contacts for intents. For Darling only, the framework is private.

import AppIntents
import AppKit
import Contacts
import ContactsUICore
import SwiftUI

var failures = 0
func check(_ ok: Bool, _ what: String) { if !ok { print("FAIL: \(what)"); failures += 1 } }

final class Listener: AvatarViewRenderingEventListener {
	var calls = 0
	func avatarViewDidFinishRendering() { calls += 1 }
}

func redPhoto() -> Data {
	let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 8, pixelsHigh: 8, bitsPerSample: 8, samplesPerPixel: 4,
	                              hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
	for x in 0..<8 { for y in 0..<8 { bitmap.setColor(NSColor(deviceRed: 1, green: 0, blue: 0, alpha: 1), atX: x, y: y) } }
	return bitmap.representation(using: .png, properties: [:])!
}

/// Shows the picture in a window and counts its red and its white pixels.
@MainActor func draw(_ contact: CNContact, _ listener: Listener? = nil) -> (red: Int, white: Int) {
	let frame = NSRect(x: 0, y: 0, width: 64, height: 64)
	let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
	let view = NSHostingView(rootView: AvatarView(contact: contact, listener: listener))
	view.frame = frame
	window.contentView = view
	window.orderFront(nil)
	RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
	guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return (-1, -1) }
	view.cacheDisplay(in: view.bounds, to: bitmap)
	var red = 0, white = 0
	for x in 0..<bitmap.pixelsWide {
		for y in 0..<bitmap.pixelsHigh {
			guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB), color.alphaComponent > 0.9 else { continue }
			if color.redComponent > 0.9 && color.greenComponent < 0.1 { red += 1 }
			if color.redComponent > 0.9 && color.greenComponent > 0.9 { white += 1 }
		}
	}
	window.orderOut(nil)
	return (red, white)
}

@MainActor func run() async {
	let named = CNMutableContact()
	named.givenName = "Ada"
	named.familyName = "Lovelace"
	let listener = Listener()
	let initials = draw(named, listener)
	check(listener.calls == 1, "the listener is told once, not \(listener.calls) times")
	check(initials.white > 0 && initials.red == 0, "initials: \(initials)")

	let photographed = named.mutableCopy() as! CNMutableContact
	photographed.imageData = redPhoto()
	let photo = draw(photographed)
	check(photo.red > 1000 && photo.white == 0, "photo: \(photo)")
	check(draw(CNContact()).red == 0, "a contact without a name")

	check(ContactEntity.typeDisplayRepresentation.name.key.isEmpty == false, "the type has a name")
	do {
		let none = try await ContactEntity.defaultQuery.entities(for: ["no such contact"])
		check(none.isEmpty, "an unknown contact is left out")
	} catch {
		check(false, "looking for an unknown contact: \(error)")
	}
	for name in ["CNContactsAppIntentDependencyManager", "CNUIMeContactMonitor"] {
		check((NSClassFromString(name) as? NSObject.Type)?.init() != nil, name)
	}
}

_ = NSApplication.shared
await run()
print(failures == 0 ? "PASS: contactsuicore_swift" : "FAILED: \(failures)")
exit(failures == 0 ? 0 : 1)
