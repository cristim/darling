// onDelete in a selectable list: click, arrows, the Delete key, a disabled row,
// two ForEach and a text field inside a row. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var selected: Set<Int> = []
var deletedFirst: [[Int]] = []
var deletedSecond: [[Int]] = []
var shared = [0, 1, 2, 3, 4]

struct Root: View {
    @State private var selection: Set<Int> = []
    @State private var first = [0, 1, 2]
    @State private var second = [10, 11, 12]
    @State private var text = "text"

    var body: some View {
        List(selection: Binding(get: { selection }, set: { selection = $0; selected = $0 })) {
            ForEach(first, id: \.self) { id in
                Text(verbatim: "first \(id)")
                    .frame(height: 30)
                    .deleteDisabled(id == 1)
            }
            .onDelete { offsets in
                deletedFirst.append(offsets.map { $0 })
                for offset in offsets.reversed() { first.remove(at: offset) }
            }
            ForEach(second, id: \.self) { id in
                HStack {
                    Text(verbatim: "second \(id)")
                    if id == 12 {
                        TextField("name", text: $text).frame(width: 100)
                    }
                }
                .frame(height: 30)
            }
            .onDelete { offsets in
                deletedSecond.append(offsets.map { $0 })
                for offset in offsets.reversed() { second.remove(at: offset) }
            }
        }
        .frame(width: 260, height: 240)
    }
}

/// Two ForEach over one array, split by position.
struct SharedRoot: View {
    @State private var selection: Set<Int> = []
    @State private var items = [0, 1, 2, 3, 4]

    var body: some View {
        List(selection: $selection) {
            ForEach(items.prefix(2), id: \.self) { id in Text(verbatim: "item \(id)").frame(height: 30) }
                .onDelete { remove($0, from: 0) }
            ForEach(items.dropFirst(2), id: \.self) { id in Text(verbatim: "item \(id)").frame(height: 30) }
                .onDelete { remove($0, from: 2) }
        }
        .frame(width: 260, height: 240)
    }

    private func remove(_ offsets: IndexSet, from start: Int) {
        for offset in offsets.reversed() { items.remove(at: start + offset) }
        shared = items
    }
}

func find<T: NSView>(_ type: T.Type, in view: NSView) -> T? {
    if let found = view as? T { return found }
    for subview in view.subviews {
        if let found = find(type, in: subview) { return found }
    }
    return nil
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let frame = NSRect(x: 100, y: 100, width: 260, height: 240)
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.title = "List delete"
window.contentView = NSHostingView(rootView: Root())
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)

func document() -> NSView {
    guard let content = window.contentView, let viewport = find(NSScrollView.self, in: content),
          let document = viewport.contentView.subviews.first else {
        print("FAIL: no list document")
        exit(1)
    }
    return document
}

/// Posted rather than sent, so that the application knows the current event.
func click(_ location: NSPoint, _ flags: NSEvent.ModifierFlags = []) {
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        let event: NSEvent? = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: flags, timestamp: ProcessInfo.processInfo.systemUptime(),
            windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1
        )
        guard let event else {
            print("FAIL: no mouse event")
            exit(1)
        }
        app.postEvent(event, atStart: false)
    }
}

/// Clicks the left part of a row, counted from the top of the list.
func click(row: Int, _ flags: NSEvent.ModifierFlags = []) {
    let list = document()
    click(list.convert(NSPoint(x: 30, y: CGFloat(row) * 30 + 15), to: nil), flags)
}

func press(_ characters: String, _ keyCode: UInt16, _ flags: NSEvent.ModifierFlags = []) {
    let event: NSEvent? = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: flags, timestamp: ProcessInfo.processInfo.systemUptime(),
        windowNumber: window.windowNumber, context: nil, characters: characters,
        charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode
    )
    guard let event else {
        print("FAIL: no key event")
        exit(1)
    }
    window.sendEvent(event)
}

func delete() { press("\u{7f}", 51) }
func up(_ flags: NSEvent.ModifierFlags = []) { press("\u{f700}", 126, flags.union([.numericPad, .function])) }
func down(_ flags: NSEvent.ModifierFlags = []) { press("\u{f701}", 125, flags.union([.numericPad, .function])) }

var beforeField: Set<Int> = []

let steps: [() -> Void] = [
    { click(row: 0) },
    {
        check(selected == [0], "a click selects the row")
        down()
        check(selected == [1], "down moves the selection")
        down(.shift)
        check(selected == [1, 2], "shift down extends it")
        delete()
    },
    {
        check(deletedFirst == [[2]], "Delete passes the offsets and skips a deleteDisabled row")
        check(selected.isEmpty, "a deletion clears the selection")
        click(row: 1)
    },
    { delete() },
    {
        check(deletedFirst.count == 1, "Delete does nothing to a deleteDisabled row")
        click(row: 2)
    },
    {
        check(selected == [10], "a click selects a row of the second ForEach")
        down(.shift)
        delete()
    },
    {
        check(deletedSecond == [[0, 1]], "the second ForEach gets its own offsets")
        check(selected.isEmpty, "nothing stays selected after the second ForEach")
        guard let field = find(NSTextField.self, in: document()) else {
            print("FAIL: no text field")
            exit(1)
        }
        click(field.convert(NSPoint(x: field.bounds.midX, y: field.bounds.midY), to: nil))
    },
    {
        check(window.firstResponder is NSText, "a text field in a row takes the keyboard focus")
        beforeField = selected
        up()
        delete()
    },
    {
        check(deletedSecond.count == 1 && deletedFirst.count == 1, "Delete in the text field deletes no row")
        check(selected == beforeField, "an arrow in the text field does not move the selection")
        click(row: 0)
    },
    {
        delete()
    },
    {
        check(deletedFirst == [[2], [0]], "a click on a row gives the list the focus back")
        click(row: 1)
    },
    {
        delete()
    },
    {
        check(deletedSecond == [[0, 1], [0]], "a later deletion gets the new offsets")
        window.contentView = NSHostingView(rootView: SharedRoot())
    },
    { click(row: 0) },
    { click(row: 3, .command) },
    { delete() },
    {
        check(shared == [1, 2, 3, 4], "only the rows of the first ForEach are deleted")
        delete()
    },
    {
        check(shared == [1, 2, 3, 4], "a second press deletes nothing")
    },
]

func run(_ index: Int) {
    guard index < steps.count else {
        print(failures == 0 ? "PASS: swiftui_gui_listdelete" : "FAIL: \(failures) check(s)")
        exit(failures == 0 ? 0 : 1)
    }
    print("info: step \(index) first=\(deletedFirst) second=\(deletedSecond) selected=\(selected.sorted()) "
        + "shared=\(shared) responder=\(String(describing: window.value(forKey: "firstResponder")))")
    steps[index]()
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { run(index + 1) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}
DispatchQueue.main.asyncAfter(deadline: .now() + 3) { run(0) }

app.run()
