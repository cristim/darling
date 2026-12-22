// Plain, bordered and automatic lists side by side. Needs a window server.
// Checks row rendering, the border inset, click selection and the selected row's
// highlight; other colors are judged from the screenshot.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var appeared: [String: Set<Int>] = [:]
var optionalPick: Int?
var requiredPick = 0

struct Rows: View {
    let list: String

    var body: some View {
        ForEach(0..<3, id: \.self) { index in
            Text(verbatim: "\(list) \(index)")
                .frame(height: 30)
                .onAppear { appeared[list, default: []].insert(index) }
        }
    }
}

struct ListsView: View {
    @State private var single: Int?
    @State private var required = 0

    var body: some View {
        HStack(spacing: 0) {
            List(selection: Binding<Int?>(get: { single }, set: { single = $0; optionalPick = $0 })) {
                Rows(list: "plain")
            }
            .listStyle(.plain)
            .frame(width: 200, height: 160)
            List(selection: Binding<Int>(get: { required }, set: { required = $0; requiredPick = $0 })) {
                Rows(list: "bordered")
            }
            .listStyle(.bordered(alternatesRowBackgrounds: true))
            .frame(width: 200, height: 160)
            List {
                Rows(list: "automatic")
            }
            .frame(width: 200, height: 160)
        }
    }
}

func viewports(in view: NSView) -> [NSScrollView] {
    if let viewport = view as? NSScrollView { return [viewport] }
    return view.subviews.flatMap { viewports(in: $0) }
}

var clickTime = 0.0

/// Clicks the middle of a row, in the list's document coordinates.
func click(row: Int, in viewport: NSScrollView, window: NSWindow, modifiers: NSEvent.ModifierFlags = []) {
    clickTime += 2
    guard let document = viewport.contentView.subviews.first else {
        check(false, "list has a document view")
        return
    }
    let point = NSPoint(x: document.bounds.midX, y: CGFloat(row) * 30 + 15)
    let location = document.convert(point, to: nil)
    for (number, type) in [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated() {
        let event: NSEvent? = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: modifiers,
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

/// Whether this row, and no other, has a background.
/// The highlight is a layer background, which cocotron's cacheDisplay does not draw, so look at the layers.
func highlights(row: Int, in viewport: NSScrollView) -> Bool {
    guard let document = viewport.contentView.subviews.first else { return false }
    var painted = Set<Int>()
    func walk(_ view: NSView) {
        if let color = view.layer?.backgroundColor, color.alpha > 0, view.bounds.width >= 100 {
            painted.insert(Int(view.convert(view.bounds, to: document).midY / 30))
        }
        view.subviews.forEach(walk)
    }
    walk(document)
    print("info: rows with a background \(painted.sorted())")
    return painted == [row]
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
let frame = NSRect(x: 100, y: 100, width: 600, height: 160)
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.title = "Lists: plain, bordered, automatic"
window.contentView = NSHostingView(rootView: ListsView())
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)

after(3) {
    guard let content = window.contentView else {
        print("FAIL: no content view")
        exit(1)
    }
    let lists = viewports(in: content).sorted {
        $0.convert($0.bounds, to: nil).minX < $1.convert($1.bounds, to: nil).minX
    }
    guard lists.count == 3 else {
        print("FAIL: expected 3 list viewports, found \(lists.count)")
        exit(1)
    }
    for name in ["plain", "bordered", "automatic"] {
        check(appeared[name] == [0, 1, 2], "\(name): all rows rendered")
    }
    check(abs(lists[0].frame.width - 200) <= 0.5, "plain: viewport fills the list")
    check(abs(lists[1].frame.width - 198) <= 0.5, "bordered: viewport inset by the border")
    check(abs(lists[2].frame.width - 200) <= 0.5, "automatic: viewport fills the list")

    click(row: 1, in: lists[0], window: window)
    click(row: 2, in: lists[1], window: window)
    click(row: 1, in: lists[2], window: window)
    after(1) {
        check(optionalPick == 1, "plain: click selects one value")
        check(requiredPick == 2, "bordered: click selects one value")
        click(row: 1, in: lists[0], window: window, modifiers: .command)
        click(row: 2, in: lists[1], window: window, modifiers: .command)
        after(1) {
            check(optionalPick == nil, "plain: command click clears the selection")
            check(requiredPick == 2, "bordered: command click keeps the selection")
            // Left selected for the screenshot.
            click(row: 1, in: lists[0], window: window)
            after(3) {
                check(highlights(row: 1, in: lists[0]), "plain: selected row is highlighted")
                print(failures == 0 ? "PASS: swiftui_gui_lists" : "FAIL: \(failures) check(s)")
                exit(failures == 0 ? 0 : 1)
            }
        }
    }
}

app.run()
