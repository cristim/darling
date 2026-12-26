// Posts from a program that links neither AppKit nor has an application object.
import Foundation
import Accessibility
func loaded(_ when: String) { print("NSApplication class \(when): \(NSClassFromString("NSApplication") != nil)") }
loaded("at start")
let announcement = AccessibilityNotification.Announcement("no application")
loaded("after init")
announcement.post()
loaded("after post")
AccessibilityNotification.Announcement("").post()
print("done")
