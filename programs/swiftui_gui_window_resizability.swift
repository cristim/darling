// windowResizability on Window scenes. Needs a window server.
// The limits are read from the window; dragging is not exercised.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func near(_ size: NSSize, _ width: CGFloat, _ height: CGFloat) -> Bool {
    abs(size.width - width) <= 1 && abs(size.height - height) <= 1
}

var openWindow: OpenWindowAction?

// String variables select the StringProtocol initializer.
let fixedTitle: String = "Fixed"
let flexibleTitle: String = "Flexible"
let minimumTitle: String = "Minimum"

struct FixedView: View {
    @Environment(\.openWindow) private var action

    var body: some View {
        Color.blue
            .frame(width: 300, height: 200)
            .onAppear { openWindow = action }
    }
}

struct FlexibleView: View {
    var body: some View {
        Color.red.frame(minWidth: 200, maxWidth: 500, minHeight: 150, maxHeight: 400)
    }
}

struct ResizabilityApp: App {
    var body: some Scene {
        Window(fixedTitle, id: "fixed") {
            FixedView()
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 600, height: 500)
        Window(flexibleTitle, id: "flexible") {
            FlexibleView()
        }
        .windowResizability(.contentSize)
        Window(minimumTitle, id: "minimum") {
            FlexibleView()
        }
        .windowResizability(.contentMinSize)
    }
}

func window(_ title: String) -> NSWindow {
    guard let window = NSApp.windows.first(where: { $0.isVisible && $0.title == title }) else {
        print("FAIL: no window \(title)")
        exit(1)
    }
    print("info: \(title) size \(window.contentView?.frame.size ?? .zero)")
    print("info: \(title) content min \(window.contentMinSize), max \(window.contentMaxSize)")
    return window
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
    guard let openWindow else {
        print("FAIL: no openWindow action")
        exit(1)
    }
    openWindow(id: "flexible")
    openWindow(id: "minimum")
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
        let fixed = window(fixedTitle)
        check(near(fixed.contentView?.frame.size ?? .zero, 300, 200), "fixed content sets the size")
        check(near(fixed.contentMinSize, 300, 200), "fixed content: minimum is its size")
        check(near(fixed.contentMaxSize, 300, 200), "fixed content: maximum is its size")

        let flexible = window(flexibleTitle)
        check(near(flexible.contentMinSize, 200, 150), "contentSize: the content's minimum")
        check(near(flexible.contentMaxSize, 500, 400), "contentSize: the content's maximum")

        let minimum = window(minimumTitle)
        check(near(minimum.contentMinSize, 200, 150), "contentMinSize: the content's minimum")
        check(
            minimum.contentMaxSize.width > 10000 && minimum.contentMaxSize.height > 10000,
            "contentMinSize: no maximum"
        )
        print(failures == 0 ? "PASS: swiftui_gui_window_resizability" : "FAIL: \(failures) check(s)")
        exit(failures == 0 ? 0 : 1)
    }
}

ResizabilityApp.main()
