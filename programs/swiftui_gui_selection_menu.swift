// A List and a Table with contextMenu(forSelectionType:menu:primaryAction:).
// Needs a private Xvfb and drive.sh: the program appends DRIVE lines and the
// script performs them with xdotool.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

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

    func updateNSView(_ view: MarkerView, context: Context) {}
}

struct Item: Identifiable {
    let id: Int
}

var observed: [String] = []

func record(_ line: String) {
    observed.append(line)
    print(line)
}

func act(_ ids: Set<Int>) {
    record("A4 act \(ids.sorted())")
}

let expectedEvents: [String] = [
    "A4 selection [1]",
    "A4 act [1]",
    "A4 act [2]",
    "A4 new []",
    "A4 act [3]",
    "A4 selection [2]",
    "A4 primary [3]",
    "A4 primary [11]",
    "A4 act [12]",
]

func finish() {
    var counts: [String: Int] = [:]
    for event in observed {
        counts[event, default: 0] += 1
    }
    var missing: [String] = []
    for event in expectedEvents {
        if counts[event, default: 0] == 0 {
            missing.append(event)
        }
    }
    if counts["A4 selection [1]", default: 0] < 2 {
        missing.append("A4 selection [1] (second)")
    }
    if missing.isEmpty {
        print("A4 done")
        exit(0)
    } else {
        print("FAIL: missing \(missing.joined(separator: ", "))")
        exit(1)
    }
}

struct Root: View {
    @State private var selection = Set<Int>()
    @State private var tableSelection = Set<Int>()

    var body: some View {
        VStack(spacing: 8) {
            List(selection: $selection) {
                ForEach(1 ..< 4, id: \.self) { row in
                    Text("Row \(row)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Marker(name: "row-\(row)"))
                }
            }
            .contextMenu(forSelectionType: Int.self) { ids in
                if ids.isEmpty {
                    Button("New") { record("A4 new \(ids.sorted())") }
                } else {
                    Button("Act") { act(ids) }
                }
            } primaryAction: { ids in
                record("A4 primary \(ids.sorted())")
            }
            .frame(width: 300, height: 130)
            .background(Marker(name: "list"))
            .onChange(of: selection) { record("A4 selection \($0.sorted())") }

            Table([Item(id: 11), Item(id: 12)], selection: $tableSelection) {
                TableColumn("ID") { (item: Item) in
                    Text("Item \(item.id)")
                        .frame(width: 150, alignment: .leading)
                        .background(Marker(name: "item-\(item.id)"))
                }
            }
            .contextMenu(forSelectionType: Int.self) { ids in
                if ids.isEmpty {
                    Button("New") {
                        finish()
                    }
                } else {
                    Button("Act") { act(ids) }
                }
            } primaryAction: { ids in
                record("A4 primary \(ids.sorted())")
            }
            .frame(width: 300, height: 130)
            .background(Marker(name: "table"))
            .onChange(of: tableSelection) { record("A4 selection \($0.sorted())") }
        }
        .padding()
    }
}

struct SelectionMenuApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func views<T: NSView>(_ type: T.Type, in view: NSView) -> [T] {
    ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { views(type, in: $0) }
}

/// The screen position, counted from the top, of a point in a marked view.
/// `fraction` is measured from the view's lower left corner.
func position(_ name: String, _ fraction: CGPoint) -> (Int, Int) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let marker = views(MarkerView.self, in: content).first(where: { $0.name == name }),
          let screen = NSScreen.screens.first else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let local = NSPoint(
        x: marker.bounds.width * fraction.x,
        y: marker.bounds.height * fraction.y
    )
    let point = marker.convert(local, to: nil)
    let x = window.frame.origin.x + point.x
    let y = screen.frame.height - (window.frame.origin.y + point.y)
    return (Int(x.rounded()), Int(y.rounded()))
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

let middle = CGPoint(x: 0.3, y: 0.5)
// Near the bottom of a container, below its rows.
let empty = CGPoint(x: 0.3, y: 0.12)

let steps: [(String, String, CGPoint)] = [
    ("click", "row-1", middle),
    ("menu", "row-1", middle),
    ("menu", "row-2", middle),
    ("menu", "list", empty),
    ("control-menu", "row-3", middle),
    ("click", "row-2", middle),
    ("double", "row-3", middle),
    ("double", "item-11", middle),
    ("menu", "item-12", middle),
    ("click", "row-1", middle),
    ("menu", "table", empty),
]

/// One step every three seconds: a menu blocks the main thread while it is open.
func run(_ index: Int) {
    guard index < steps.count else { return }
    let (operation, name, fraction) = steps[index]
    let (x, y) = position(name, fraction)
    print("DRIVE \(operation) \(x) \(y)")
    after(3) { run(index + 1) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 120) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    NSApp.activate(ignoringOtherApps: true)
    run(0)
}

SelectionMenuApp.main()
