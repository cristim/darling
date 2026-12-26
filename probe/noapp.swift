// Posts from a program that links neither AppKit nor has an application object.
import Foundation
import Accessibility
print("NSApplication class before: \(NSClassFromString("NSApplication") != nil)")
AccessibilityNotification.Announcement("no application").post()
AccessibilityNotification.Announcement("").post()
print("NSApplication class after: \(NSClassFromString("NSApplication") != nil)")
