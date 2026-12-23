// Three outlines side by side: List(_:children:rowContent:), an OutlineGroup
// in a List that selects by id, and one that selects by each row's tag. Needs a window server. Take a
// screenshot at "info: screenshot now": chevrons on branches only (also on the
// empty folder), turned down on open branches, children indented.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_outline" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var selection: Set<String> = []
var tagSelection: Set<Int> = []

struct Item: Identifiable {
    let id: String
    var children: [Item]?
    var number: Int { id.hashValue }
}

/// Marks where a SwiftUI view is, without taking its clicks.
final class MarkerView: NSView {
    var name = ""
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

struct Marker: NSViewRepresentable {
    let name: String

    func makeNSView(context: Context) -> MarkerView {
        let view = MarkerView(frame: .zero)
        view.name = name
        return view
    }

    func updateNSView(_ view: MarkerView, context: Context) { view.name = name }
}

struct Root: View {
    @State private var items = [
        Item(id: "folder", children: [
            Item(id: "inner", children: [Item(id: "deep", children: nil)]),
            Item(id: "child", children: nil),
        ]),
        Item(id: "empty", children: []),
        Item(id: "file", children: nil),
    ]
    @State private var selected: Set<String> = []
    @State private var tagged: Set<Int> = []

    var body: some View {
        VStack {
            Button(action: change) {
                Text("Change the data").frame(width: 200, height: 24)
            }
            .background(Marker(name: "change"))
            HStack(alignment: .top, spacing: 12) {
                List(items, children: \.children) { item in
                    Text(item.id).background(Marker(name: item.id))
                }
                List(selection: Binding(get: { selected }, set: { selected = $0; selection = $0 })) {
                    OutlineGroup(items, children: \.children) { item in
                        Text(item.id).background(Marker(name: "s-" + item.id))
                    }
                }
                List(selection: Binding(get: { tagged }, set: { tagged = $0; tagSelection = $0 })) {
                    OutlineGroup(items, children: \.children) { item in
                        Text(item.id).background(Marker(name: "t-" + item.id)).tag(item.number)
                    }
                }
            }
        }
        .padding()
    }

    // Gives the empty folder and the file a child each. Only a row that was
    // opened before shows it, and a leaf cannot have been opened.
    private func change() {
        items[1].children = [Item(id: "late", children: nil)]
        items[2].children = [Item(id: "never", children: nil)]
    }
}

struct OutlineApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    if view.isHidden { return [] }
    return ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

var content: NSView!

func marker(_ name: String) -> MarkerView? {
    markers(in: content).first { $0.name == name }
}

func shown(_ names: [String]) -> [String] {
    names.filter { marker($0) != nil }
}

func frame(_ name: String) -> NSRect {
    marker(name).map { $0.convert($0.bounds, to: nil) } ?? .zero
}

var eventNumber = 0

/// Clicks in the middle of a marked view, or on the chevron left of it.
func click(_ name: String, chevron: Bool = false) {
    guard let window = content.window, let marker = marker(name) else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    // The chevron is 16 points wide and 4 points before the row content.
    let x = chevron ? -12 : marker.bounds.midX
    let location = marker.convert(NSPoint(x: x, y: marker.bounds.midY), to: nil)
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        eventNumber += 1
        guard let event = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime(), windowNumber: window.windowNumber, context: nil,
            eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        ) else {
            print("FAIL: no mouse event")
            exit(1)
        }
        window.sendEvent(event)
    }
}

// Every marker with its height in the window and its identity: shows rows that stay or are made again.
func describe() {
    let all = markers(in: content).map { marker -> String in
        let y = Int(marker.convert(marker.bounds, to: nil).midY)
        let x = Int(marker.convert(marker.bounds, to: nil).minX)
        return "\(marker.name)@\(x),\(y)#\(UInt(bitPattern: ObjectIdentifier(marker).hashValue) % 100000)"
    }
    print("info: markers \(all.joined(separator: " ")) selection=\(selection)")
}

func run(_ steps: [() -> Void]) {
    guard let step = steps.first else { finish() }
    describe()
    step()
    after(1.5) { run(Array(steps.dropFirst())) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

let names = ["folder", "inner", "deep", "child", "empty", "late", "file", "never"]
let closed = ["folder", "empty", "file"]

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let view = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    content = view
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        run([
            {
                check(shown(names) == closed, "children are hidden at first \(shown(names))")
                click("file", chevron: true)
                click("empty", chevron: true)
                click("folder", chevron: true)
            },
            {
                check(shown(names) == ["folder", "inner", "child", "empty", "file"],
                      "the folder opens one level \(shown(names))")
                check(frame("child").minX > frame("folder").minX + 8, "children are indented")
                check(frame("child").midY != frame("inner").midY, "each node has its own row")
                click("inner", chevron: true)
            },
            {
                check(marker("deep") != nil, "a nested branch opens")
                print("info: screenshot now")
            },
            {},
            {},
            { click("folder", chevron: true) },
            {
                check(shown(names) == closed, "closing hides the whole subtree \(shown(names))")
                click("folder", chevron: true)
            },
            {
                check(marker("deep") != nil, "the nested branch is still open after reopening")
                click("change")
            },
            {
                check(marker("late") != nil, "the empty folder was open and shows its new child")
                check(marker("never") == nil, "the former leaf stays closed")
                check(marker("deep") != nil, "expansion survives the data change")
                check(shown(["s-folder", "s-child"]) == ["s-folder"], "the two outlines open separately")
                click("s-folder", chevron: true)
            },
            {
                check(selection.isEmpty, "the chevron does not select \(selection)")
                check(marker("s-child") != nil, "the selectable outline opens")
                if marker("s-child") != nil { click("s-child") }
            },
            {
                check(selection == ["child"], "a child row is selectable \(selection)")
                click("t-folder", chevron: true)
            },
            {
                check(tagSelection.isEmpty, "the chevron does not select a tagged row \(tagSelection)")
                check(marker("t-child") != nil, "the tagged outline opens")
                if marker("t-child") != nil { click("t-child") }
            },
            { check(tagSelection == ["child".hashValue], "a click selects the row's tag \(tagSelection)") },
        ])
    }
}

OutlineApp.main()
