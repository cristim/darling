// toggleSidebar: sent to nil, as a menu item without a target sends it. Needs a
// window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_split_toggle" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var writes: [NavigationSplitViewVisibility] = []

struct Root: View {
    @State private var visibility: NavigationSplitViewVisibility = .all

    var body: some View {
        VStack(spacing: 0) {
            Color.red.frame(height: 40)
            NavigationSplitView(columnVisibility: Binding(
                get: { visibility },
                set: { writes.append($0); visibility = $0 }
            )) {
                Color.gray
            } detail: {
                Color.blue
            }
        }
        .frame(width: 700, height: 400)
    }
}

struct ToggleApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

final class KeyView: NSView {
    override func acceptsFirstResponder() -> Bool { true }
}

func splitViews(in view: NSView) -> [NSSplitView] {
    ((view as? NSSplitView).map { [$0] } ?? []) + view.subviews.flatMap { splitViews(in: $0) }
}

let toggleSidebar = Selector(("toggleSidebar:"))

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let splitView = splitViews(in: content).first else {
        print("FAIL: no window with a split view")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)

    let column = KeyView()
    splitView.arrangedSubviews[1].subviews.first?.addSubview(column)
    let sibling = KeyView()
    content.addSubview(sibling)

    let menu = NSMenu(title: "View")
    let item = menu.addItem(withTitle: "Toggle Sidebar", action: toggleSidebar, keyEquivalent: "")

    var cases: [(String, NSResponder?)] = [
        ("focus in a column", column),
        ("focus beside the split view", sibling),
        ("the window as first responder", nil),
    ]
    var expected = 0

    func isCollapsed() -> Bool {
        splitView.isSubviewCollapsed(splitView.arrangedSubviews[0])
    }

    func next() {
        guard !cases.isEmpty else { finish() }
        let (name, responder) = cases.removeFirst()
        _ = window.makeFirstResponder(responder)
        item.isEnabled = false
        menu.update()
        check(item.isEnabled, "\(name): the menu item is enabled")
        check(NSApp.sendAction(toggleSidebar, to: nil, from: item), "\(name): the action is delivered")
        expected += 1
        after(1) {
            check(isCollapsed() == (expected % 2 == 1), "\(name): the sidebar toggled")
            check(writes.count == expected, "\(name): the binding follows (\(writes.count))")
            next()
        }
    }

    after(1) { next() }
}

ToggleApp.main()
