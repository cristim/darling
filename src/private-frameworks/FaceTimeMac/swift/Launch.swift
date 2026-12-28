// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation
import UIKit

/// How the application was started. It reads both flags directly from the object, so they stay the first two fields.
public final class LaunchContext {
	public var launchedToTest = false
	public var launchedByUserActivity = false
	public static let shared = LaunchContext()
}

/// An URL that the application was asked to open, with what is known about the sender.
public struct OpenURL {
	let url: URL
	let isLaunchUrl: Bool
	let hasNoPromptEntitlement: Bool
	let hasCallLaunchEntitlement: Bool
	let isFromTrustedProcess: Bool

	public init(url: URL, isLaunchUrl: Bool, hasNoPromptEntitlement: Bool, hasCallLaunchEntitlement: Bool, isFromTrustedProcess: Bool) {
		self.url = url
		self.isLaunchUrl = isLaunchUrl
		self.hasNoPromptEntitlement = hasNoPromptEntitlement
		self.hasCallLaunchEntitlement = hasCallLaunchEntitlement
		self.isFromTrustedProcess = isFromTrustedProcess
	}

	/// The sender's entitlements are not known here, so it counts as untrusted.
	public init?(context: UIOpenURLContext, isLaunchUrl: Bool) {
		self.init(url: context.url, isLaunchUrl: isLaunchUrl, hasNoPromptEntitlement: false, hasCallLaunchEntitlement: false,
			isFromTrustedProcess: false)
	}
}

extension NSNotificationName {
	// GUESS: the text of the name; it only has to be the same for everybody who uses this constant.
	public static let recentsBecameVisible = NSNotificationName("FaceTimeMacRecentsBecameVisible")
}

public final class Defaults {
	public static let shared = Defaults()

	// GUESS: the name of the setting.
	public var isAlwaysOnTop: Bool {
		get { UserDefaults.standard.bool(forKey: "alwaysOnTop") }
		set { UserDefaults.standard.set(newValue, forKey: "alwaysOnTop") }
	}
}
