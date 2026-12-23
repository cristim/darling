// A three column sortable table, a two column one and the same one inset.
// Needs a window server.
// Checks row order after header clicks, click selection and column positions;
// the sort arrow, header alignment, row stripes and the rounded highlight of
// the inset table are judged from the screenshot.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

struct File: Identifiable {
    let id: Int
    let name: String
    let size: Int
}

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

/// Where each cell was last laid out, by table, column and row.
var cells: [String: CGRect] = [:]
var selected: Set<Int> = []
var sorted = "none"
var toggleSize: () -> Void = {}

struct Cell: View {
    let key: String
    let text: String

    var body: some View {
        Text(verbatim: text)
            .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)
            .background(GeometryReader { proxy -> Color in
                cells[key] = proxy.frame(in: .global)
                return Color.clear
            })
    }
}

struct TablesView: View {
    @State private var files = [
        File(id: 1, name: "file2", size: 20),
        File(id: 2, name: "file10", size: 30),
        File(id: 3, name: "file9", size: 10),
    ]
    @State private var order: [KeyPathComparator<File>] = []
    @State private var selection: Set<Int> = []
    @State private var other: Set<Int> = []
    @State private var inset: Set<Int> = []
    @State private var hidesSize = false

    var body: some View {
        let nameTitle = "Name"
        let sizeTitle = "Size"
        let sizeColumn = TableColumn(sizeTitle, value: \File.size) { (file: File) in
            Cell(key: "size \(file.name)", text: String(file.size))
        }
        .width(100)
        HStack(spacing: 0) {
            Table(files, selection: Binding(get: { selection }, set: { selection = $0; selected = $0 }),
                  sortOrder: $order) {
                TableColumn(nameTitle, value: \File.name).width(150)
                // An optional column, which is what an app's `if` produces.
                hidesSize ? nil : sizeColumn
                TableColumn("Kind") { (file: File) in
                    Cell(key: "kind \(file.name)", text: "text")
                }
                .width(150)
            }
            .frame(width: 400, height: 200)
            Table(files, selection: $other) {
                TableColumn("A") { (file: File) in Cell(key: "a \(file.name)", text: file.name) }
                    .width(min: 40, ideal: 60)
                TableColumn("B") { (file: File) in Cell(key: "b \(file.name)", text: String(file.size)) }
                    .width(min: 40, ideal: 60)
            }
            .frame(width: 200, height: 200)
            Table(files, selection: $inset) {
                TableColumn("A") { (file: File) in Cell(key: "c \(file.name)", text: file.name) }
                    .width(min: 40, ideal: 60)
                TableColumn("B") { (file: File) in Cell(key: "d \(file.name)", text: String(file.size)) }
                    .width(min: 40, ideal: 60)
            }
            .tableStyle(.inset(alternatesRowBackgrounds: false))
            .frame(width: 200, height: 200)
        }
        .onAppear { toggleSize = { hidesSize.toggle() } }
        .onChange(of: order) { _, new in
            files.sort(using: new)
            guard var first = new.first else { return }
            let direction = first.order == .forward ? "forward" : "reverse"
            first.order = .forward
            sorted = "\(first == KeyPathComparator(\File.size) ? "size" : "name") \(direction)"
        }
    }
}

var clickTime = 0.0

/// Clicks a point given from the top left corner of the content.
func click(x: CGFloat, y: CGFloat, window: NSWindow, traced: Bool = false) {
    clickTime += 2
    let location = NSPoint(x: x, y: 200 - y)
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
        if traced { print("info: click at \(x): sending mouse \(number == 0 ? "down" : "up")") }
        window.sendEvent(event)
        if traced { print("info: click at \(x): mouse \(number == 0 ? "down" : "up") returned") }
    }
}

/// File names in the order a column shows them.
func rows(_ column: String) -> String {
    ["file2", "file9", "file10"]
        .compactMap { name in cells["\(column) \(name)"].map { (name, $0.minY) } }
        .sorted { $0.1 < $1.1 }
        .map(\.0)
        .joined(separator: ",")
}

func report() {
    let names = selected.sorted().map { [1: "file2", 2: "file10", 3: "file9"][$0] ?? "?" }
    print("info: order=\(sorted) rows=\(rows("size")) selected=\(names.joined(separator: ","))")
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    let answered = DispatchSemaphore(value: 0)
    DispatchQueue.main.async { answered.signal() }
    let responds = answered.wait(timeout: .now() + 2) == .success
    print("info: main queue \(responds ? "responds" : "does not respond")")
    _exit(1)
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let frame = NSRect(x: 100, y: 100, width: 800, height: 200)
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.title = "Tables: three columns, two columns, inset"
window.contentView = NSHostingView(rootView: TablesView())
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)

// Header labels start 8 points into their column; the header is 24 points high.
let nameHeader: CGFloat = 14
let sizeHeader: CGFloat = 164

func hideAndShow() {
    let before = cells["kind file2"]?.minX ?? 0
    cells = [:]
    toggleSize()
    after(1) {
        check(cells["size file2"] == nil, "hidden column is gone")
        check(abs((cells["kind file2"]?.minX ?? 0) - (before - 100)) <= 0.5, "next column moves left")
        cells = [:]
        toggleSize()
        after(1) {
            check(abs((cells["size file2"]?.minX ?? 0) - (before - 100)) <= 0.5, "column shows again")
            check(abs((cells["kind file2"]?.minX ?? 0) - before) <= 0.5, "next column moves back")
            print(failures == 0 ? "PASS: swiftui_gui_table" : "FAIL: \(failures) check(s)")
            // Left open for the screenshot.
            after(3) { exit(failures == 0 ? 0 : 1) }
        }
    }
}

after(3) {
    report()
    check(rows("size") == "file2,file10,file9", "rows start in data order")
    for name in ["file2", "file10", "file9"] {
        if let size = cells["size \(name)"], let kind = cells["kind \(name)"] {
            check(abs(kind.minX - size.minX - 100) <= 0.5, "\(name): three columns are aligned")
        } else {
            check(false, "\(name): both cells laid out")
        }
        if let a = cells["a \(name)"], let b = cells["b \(name)"] {
            check(abs(b.minX - a.minX - 100) <= 0.5, "\(name): two columns are aligned")
        } else {
            check(false, "\(name): both cells of the second table laid out")
        }
    }
    // The second table starts at 400 and the inset one at 600, both 200 wide.
    for (first, last, left, right) in [("a", "b", 400.0, 600.0), ("c", "d", 616.0, 784.0)] {
        let start = cells["\(first) file2"]?.minX ?? 0
        let end = cells["\(last) file2"]?.maxX ?? 0
        print("info: column \(first) starts at \(start), column \(last) ends at \(end)")
        check(abs(start - left) <= 0.5 && abs(end - right) <= 0.5, "columns \(first) and \(last) fit their inset")
    }
    if let cell = cells["c file10"] {
        // Left selected for the screenshot.
        click(x: cell.midX, y: cell.midY, window: window)
    } else {
        check(false, "inset table has a row to click")
    }
    guard let row = cells["size file2"] else {
        print("FAIL: no row to click")
        exit(1)
    }
    click(x: row.midX, y: row.midY, window: window)
    after(1) {
        check(selected == [1], "click selects file2")
        click(x: nameHeader, y: 12, window: window, traced: true)
        after(1) {
            report()
            check(sorted == "name forward" && rows("size") == "file2,file9,file10", "name sorts forward")
            check(selected == [1], "selection survives the sort")
            click(x: nameHeader, y: 12, window: window, traced: true)
            after(1) {
                report()
                check(sorted == "name reverse" && rows("size") == "file10,file9,file2", "name sorts in reverse")
                click(x: sizeHeader, y: 12, window: window, traced: true)
                after(1) {
                    report()
                    check(sorted == "size forward" && rows("size") == "file9,file2,file10", "size sorts forward")
                    check(selected == [1], "selection survives every sort")
                    hideAndShow()
                }
            }
        }
    }
}

app.run()
