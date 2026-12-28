// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation

// GUESS: no requirement is known.
public protocol PowerSaverManaging: AnyObject {}

public protocol PowerSaverObserver {
	func update(with manager: any PowerSaverManaging)
}

extension NSNotificationName {
	// GUESS: the text of the name; it only has to be the same for everybody who uses this constant.
	public static var showAddPeople: NSNotificationName { NSNotificationName("ConversationKitShowAddPeople") }
}

// GUESS: no requirement is known.
public protocol SpamModelable {}

// GUESS: what the only field of the class is for. It makes an object as large as on macOS, because an application was
// compiled for that size.
protocol SpamReporter {}

open class ReportSpamManager {
	var reporter: (any SpamReporter)?

	public init() {}

	/// Darling has nobody to report a call to.
	public final func reportFaceTimeCallSpam<Call: SpamModelable>(call: Call) {
		NSLog("STUB: ConversationKit.ReportSpamManager.reportFaceTimeCallSpam reports nothing")
	}
}
