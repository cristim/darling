// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation

/// A video or audio message. Darling has no store for them, so nothing makes one.
open class Message: NSObject {}

// GUESS: the cases, only that the enumerations exist is known.
public enum MessageType { case audio, video }
public enum MailboxType { case inbox, trash }
public enum MessageStoreProvider { case faceTime, telephony }

/// Which messages to look for.
public enum MessageStoreQuery {
	case recordUUID([UUID])
	case voicemailID([Int32])
	case and([MessageStoreQuery])
	case types([MessageType])
	case mailbox([MailboxType])
	case providers([MessageStoreProvider])

	public static func && (left: MessageStoreQuery, right: MessageStoreQuery) -> MessageStoreQuery { .and([left, right]) }
}
