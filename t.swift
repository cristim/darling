// Which environment a custom view sees when it is directly a child of a list or of another container. Public API only.
import AppKit
import SwiftUI

private struct MarkKey: EnvironmentKey { static let defaultValue = "none" }
extension EnvironmentValues { var mark: String { get { self[MarkKey.self] } set { self[MarkKey.self] = newValue } } }
final class Log { static var lines: [String] = [] }

struct MarkView: View {
    let name: String
    @Environment(\.mark) var mark
    var body: some View { Log.lines.append("\(name): \(mark)"); return Text(name) }
}
struct Placing: _VariadicView_UnaryViewRoot {
    @ViewBuilder func body(children: _VariadicView.Children) -> some View {
        VStack {
            ForEach(children) { $0.environment(\.mark, "on child") }
            ForEach(children) { child in VStack { child }.environment(\.mark, "on stack") }
        }
    }
}
struct Prominence: View {
    let name: String
    @Environment(\.backgroundProminence) var prominence
    var body: some View { Log.lines.append("\(name): \(prominence == .increased)"); return Text(name) }
}
struct Selected: View {
    @State var value: String? = "direct"
    var body: some View {
        List(selection: $value) {
            Prominence(name: "direct").tag("direct" as String?)
            HStack { Prominence(name: "in stack") }.tag("in stack" as String?)
        }
    }
}
struct TintStyleRow: View { var body: some View { Rectangle().fill(.tint).frame(height: 30) } }
struct Tints: View {
    var body: some View {
        List {
            Rectangle().fill(.tint).frame(height: 30).listItemTint(.red)
            TintStyleRow().listItemTint(.blue)
            HStack { TintStyleRow() }.listItemTint(.purple)
            Label("symbol", systemImage: "square.fill").font(.system(size: 30)).listItemTint(.orange)
            Rectangle().fill(.tint).frame(height: 30)
        }.tint(.green)
    }
}
func tables(_ v: NSView) -> [NSTableView] { (v as? NSTableView).map { [$0] } ?? [] + v.subviews.flatMap(tables) }
func spin(_ t: Double) {
    let end = Date(timeIntervalSinceNow: t)
    while Date() < end {
        if let e = NSApp.nextEvent(matching: .any, until: min(end, Date(timeIntervalSinceNow: 0.05)), inMode: .default, dequeue: true) { NSApp.sendEvent(e) }
    }
}
func open(_ name: String, _ content: some View, _ then: (NSWindow, NSTableView?) -> Void) {
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 300, height: 400), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: content)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    spin(1.5)
    print("== \(name)")
    then(window, tables(window.contentView!).first)
    window.close()
}
func flush(_ what: String) { print("  \(what): \(Log.lines)"); Log.lines = [] }

setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.finishLaunching()
print("Version", ProcessInfo.processInfo.operatingSystemVersionString)
open("container that sets a value around its children", _VariadicView.Tree(Placing()) {
    MarkView(name: "direct"); HStack { MarkView(name: "in stack") }
}.environment(\.mark, "around container")) { _, _ in flush("bodies") }
open("selected rows", Selected()) { window, table in
    flush("start")
    guard let table else { print("no table"); return }
    window.makeFirstResponder(table); spin(1); flush("list focused, row 0 selected, emphasized \(table.rowView(atRow: 0, makeIfNecessary: false)?.isEmphasized ?? false)")
    table.selectRowIndexes([1], byExtendingSelection: false); spin(1); flush("row 1 selected, emphasized \(table.rowView(atRow: 1, makeIfNecessary: false)?.isEmphasized ?? false)")
    window.makeFirstResponder(nil); spin(1); flush("focus removed")
}
open("item tints: leaf red, custom blue, stack purple, symbol orange, none (list is green)", Tints()) { _, table in
    guard let table else { print("no table"); return }
    for row in 0..<table.numberOfRows {
        guard let view = table.rowView(atRow: row, makeIfNecessary: true), let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { continue }
        view.cacheDisplay(in: view.bounds, to: rep)
        var counts: [String: Int] = [:]
        for x in stride(from: 0, to: rep.pixelsWide, by: 3) { for y in stride(from: 0, to: rep.pixelsHigh, by: 3) {
            guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), c.alphaComponent > 0.9, max(c.redComponent, c.greenComponent, c.blueComponent) - min(c.redComponent, c.greenComponent, c.blueComponent) > 0.3 else { continue }
            counts[String(format: "%.1f %.1f %.1f", c.redComponent, c.greenComponent, c.blueComponent), default: 0] += 1
        } }
        print("  row \(row): \(counts.sorted { $0.value > $1.value }.prefix(2).map { "\($0.key) x\($0.value)" })")
    }
}
print("END")
