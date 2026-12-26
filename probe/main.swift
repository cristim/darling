// Initial values and results of the documented SharedWithYou API, and NSView-level facts about one class
// that is asked for by name. Lists no methods, properties or ivars. One question per process.
import AppKit
import SharedWithYou
import SwiftUI

_ = NSApplication.shared
func view() -> SWCollaborationView { SWCollaborationView(itemProvider: NSItemProvider()) }
let q = CommandLine.arguments.dropFirst().first ?? ""
MainActor.assumeIsolated {
    switch q {
    case "identifier":
        // Not in the public API. Notes imports this exported getter, which returns a struct around one NSString.
        guard let p = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "$sSo23NSToolbarItemIdentifiera13SharedWithYouE11collaborateABvgZ") else { print("no symbol"); return }
        let get = unsafeBitCast(p, to: (@convention(c) () -> Unmanaged<NSString>).self)
        print(get().takeUnretainedValue())
    case "text":
        let v = view()
        print([v.headerTitle, v.headerSubtitle, v.manageButtonTitle].map { $0.debugDescription })
    case "image": let v = view(); print(v.headerImage.size)
    case "counts": print(view().activeParticipantCount)
    case "size": let v = view(); print(v.frame, v.intrinsicContentSize, v.fittingSize, v.isFlipped)
    case "menu": let m = view().menuFormRepresentation; print(m.title.debugDescription, m.isEnabled, m.hasSubmenu, m.image != nil)
    case "set":
        let v = view()
        v.headerTitle = "T"; v.headerSubtitle = "S"; v.manageButtonTitle = "M"; v.activeParticipantCount = 3
        print(v.headerTitle, v.headerSubtitle, v.manageButtonTitle, v.activeParticipantCount, v.intrinsicContentSize)
    case "content":
        let v = view(); let n = v.subviews.count
        v.setDetailViewListContent(Text("row")); v.setShowManageButton(false)
        print("subviews", n, v.subviews.count, v.intrinsicContentSize)
    case "dismiss":
        var called = false
        view().dismissPopover { called = true }
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 1)); print("completion", called)
    case "button":
        guard let c = NSClassFromString("_SWCollaborationButtonView") else { print("no class"); return }
        print(c.superclass().map { NSStringFromClass($0) } ?? "none")
    case "button-init":
        guard let c = NSClassFromString("_SWCollaborationButtonView") as? NSView.Type else { print("not an NSView"); return }
        let v = c.init(frame: NSRect(x: 0, y: 0, width: 40, height: 30)); print(v.frame, v.intrinsicContentSize)
    case "contains-button":
        guard let c = NSClassFromString("_SWCollaborationButtonView") else { print("no class"); return }
        func holds(_ v: NSView) -> Bool { v.isKind(of: c) || v.subviews.contains(where: holds) }
        let v = view(); print("at init", holds(v)); v.frame = NSRect(x: 0, y: 0, width: 60, height: 30); v.layoutSubtreeIfNeeded(); print("after layout", holds(v))
    case "shows-count": print(view().value(forKey: "showsParticipantCount") ?? "nil")
    case "pending": print(view().value(forKey: "pendingAccessRequestsCount") ?? "nil")
    default: exit(64)
    }
}
