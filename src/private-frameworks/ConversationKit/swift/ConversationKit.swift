// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation

// GUESS: no requirement is known.
public protocol PowerSaverManaging {}

public protocol PowerSaverObserver {
	func update(with manager: any PowerSaverManaging)
}

extension NSNotificationName {
	// GUESS: the text of the name; it only has to be the same for everybody who uses this constant.
	public static var showAddPeople: NSNotificationName { NSNotificationName("ConversationKitShowAddPeople") }
}
