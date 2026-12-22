// navigationTitle and navigationSubtitle reach the window of a hosting content view, and the previous
// title comes back when they go away. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var setTitles: (String?, String?) -> Void = { _, _ in }

struct Titled: View {
    @State private var title: String? = "Root"
    @State private var subtitle: String? = "3 items"

    var body: some View {
        VStack {
            if let title {
                Color.red.navigationTitle(title)
            }
            if let subtitle {
                Color.blue.navigationSubtitle(subtitle)
            }
        }
        .onAppear { setTitles = { title = $0; subtitle = $1 } }
    }
}

struct Columns: View {
    var body: some View {
        NavigationSplitView {
            Color.gray.navigationSubtitle("from the sidebar")
        } detail: {
            Color.blue.navigationTitle("From the detail")
        }
    }
}

var windows: [NSWindow] = []

func host<Content: View>(_ content: Content, title: String, hidesTitle: Bool = false) -> NSWindow {
    let frame = NSRect(x: 40, y: 40, width: 500, height: 300)
    let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.title = title
    if hidesTitle {
        window.titleVisibility = .hidden
    }
    let view = NSHostingView(rootView: content)
    view.frame = NSRect(origin: .zero, size: frame.size)
    window.contentView = view
    window.orderFront(nil)
    windows.append(window)
    return window
}

func settle(_ seconds: Double = 1) {
    let end = Date().addingTimeInterval(seconds)
    repeat {
        windows.forEach { $0.contentView?.layoutSubtreeIfNeeded() }
        RunLoop.current.run(until: Date().addingTimeInterval(0.02))
    } while Date() < end
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

_ = NSApplication.shared

let window = host(Titled(), title: "Scene")
settle(2)
print("info: title '\(window.title)', subtitle '\(window.subtitle)'")
check(window.title == "Root", "the title is in the window")
check(window.subtitle == "3 items", "the subtitle is in the window")
setTitles("Next", "4 items")
settle()
check(window.title == "Next" && window.subtitle == "4 items", "both follow a change")
setTitles(nil, nil)
settle()
check(window.title == "Scene", "the previous title comes back")
check(window.subtitle == "", "the previous subtitle comes back")
window.orderOut(nil)

let hidden = host(Titled(), title: "Scene", hidesTitle: true)
settle(2)
check(hidden.title == "Root" && hidden.titleVisibility == .hidden, "a hidden title bar stays hidden")
setTitles(nil, nil)
settle()
check(hidden.titleVisibility == .hidden, "and stays hidden after the title is removed")
hidden.orderOut(nil)

let split = host(Columns(), title: "Scene")
settle(3)
print("info: split title '\(split.title)', subtitle '\(split.subtitle)'")
check(split.title == "From the detail", "a title set in a column reaches the window")
check(split.subtitle == "from the sidebar", "a subtitle set in a column reaches the window")

print(failures == 0 ? "PASS: swiftui_gui_navigation_title" : "FAIL: \(failures) check(s)")
exit(failures == 0 ? 0 : 1)
