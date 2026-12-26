// Copyright (C) 2026 Lubos Dolezel
//
// AccessibilityNotification.Announcement: text that an app asks an assistive app to speak.

import Foundation

@available(macOS 14.0, *)
public enum AccessibilityNotification {
    public struct Announcement {
        public var _info: NSAttributedString

        public init(_ announcement: String) {
            _info = NSAttributedString(string: announcement)
        }

        public init(_ announcement: AttributedString) {
            _info = NSAttributedString(announcement)
        }

        public init(_ announcement: NSAttributedString) {
            _info = announcement
        }
    }
}

@available(macOS 14.0, *)
public protocol _AccessibilityNotifications {
    var _info: NSAttributedString { get }
}

@available(macOS 14.0, *)
extension AccessibilityNotification.Announcement: _AccessibilityNotifications {}

@available(macOS 14.0, *)
extension _AccessibilityNotifications {
    /// Posts AppKit's announcement notification on the application. As on macOS (observed with an AXObserver), the
    /// announcement is always an attributed string, an empty one is posted too, and the priority is only an attribute
    /// of the text: there is no NSAccessibilityPriorityKey.
    public func post() {
        // AppKit is looked up instead of linked, so that a program without a user interface does not load it.
        typealias Post = @convention(c) (AnyObject, NSString, NSDictionary) -> Void
        let loadedImages = UnsafeMutableRawPointer(bitPattern: -2) // RTLD_DEFAULT, a cast that Swift does not import
        guard let post = dlsym(loadedImages, "NSAccessibilityPostNotificationWithUserInfo"),
              let application = dlsym(loadedImages, "NSApp")?.load(as: AnyObject?.self) else {
            return // Without an application there is no element to post on.
        }
        unsafeBitCast(post, to: Post.self)(application, "AXAnnouncementRequested", ["AXAnnouncementKey": _info])
    }
}
