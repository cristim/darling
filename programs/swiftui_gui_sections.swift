// Collapsible sections in a sidebar list. Needs a window server.
// Clicks the first section's chevron twice; take the screenshots from the
// "info: screenshot" lines.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var shown: [String: Set<Int>] = [:]
var expandedValue = false

struct Rows: View {
    let section: String

    var body: some View {
        ForEach(0..<2, id: \.self) { index in
            Text(verbatim: "\(section) row \(index)")
                .frame(height: 20)
                .onAppear { shown[section, default: []].insert(index) }
                .onDisappear { shown[section, default: []].remove(index) }
        }
    }
}

// A String variable selects the StringProtocol initializer.
let fixedTitle: String = "Not collapsible"

struct SectionsView: View {
    @State private var first = false

    var body: some View {
        List {
            Section("First", isExpanded: Binding<Bool>(get: { first }, set: { first = $0; expandedValue = $0 })) {
                Rows(section: "first")
            }
            Section(fixedTitle, isExpanded: .constant(false)) {
                Rows(section: "fixed")
            }
            .collapsible(false)
        }
        .listStyle(.sidebar)
        .environment(\.defaultMinListHeaderHeight, 30)
        .frame(width: 220, height: 200)
    }
}

func viewport(in view: NSView) -> NSScrollView? {
    if let found = view as? NSScrollView { return found }
    return view.subviews.lazy.compactMap { viewport(in: $0) }.first
}

var clickTime = 0.0

/// Clicks the chevron of the first header: 16 pt wide, 16 pt from the list's
/// right edge, centred in the 30 pt header below the 6 pt top padding.
func clickChevron(in window: NSWindow) {
    guard let content = window.contentView, let list = viewport(in: content),
          let document = list.contentView.subviews.first else {
        check(false, "list has a document view")
        return
    }
    let location = document.convert(NSPoint(x: document.bounds.maxX - 24, y: 21), to: nil)
    clickTime += 2
    for (number, type) in [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated() {
        let event: NSEvent? = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: clickTime + Double(number) / 10, windowNumber: window.windowNumber, context: nil,
            eventNumber: number + 1, clickCount: 1, pressure: number == 0 ? 1 : 0
        )
        guard let event else {
            check(false, "mouse event created")
            return
        }
        window.sendEvent(event)
    }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let frame = NSRect(x: 100, y: 100, width: 220, height: 200)
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.title = "Sections"
window.contentView = NSHostingView(rootView: SectionsView())
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)

after(3) {
    check(shown["first", default: []].isEmpty, "collapsed section hides its rows")
    check(shown["fixed"] == [0, 1], "non-collapsible section keeps its rows")
    print("info: screenshot collapsed")
    after(3) {
        clickChevron(in: window)
        after(1) {
            check(expandedValue, "chevron click expands")
            check(shown["first"] == [0, 1], "expanded section shows its rows")
            check(shown["fixed"] == [0, 1], "expanded: non-collapsible section keeps its rows")
            print("info: screenshot expanded")
            after(3) {
                clickChevron(in: window)
                after(1) {
                    check(!expandedValue, "second click collapses")
                    check(shown["first", default: []].isEmpty, "collapsed again: rows gone")
                    check(shown["fixed"] == [0, 1], "collapsed again: non-collapsible section keeps its rows")
                    print(failures == 0 ? "PASS: swiftui_gui_sections" : "FAIL: \(failures) check(s)")
                    exit(failures == 0 ? 0 : 1)
                }
            }
        }
    }
}

app.run()
