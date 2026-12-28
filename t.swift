// The colour of a label's symbol in buttons, tables, popovers and sheets of SwiftUI lists. Public API only.
import AppKit
import SwiftUI

let symbolFont = Font.system(size: 26)
struct Symbol: View { var body: some View { Label { Text(verbatim: " ") } icon: { Image(systemName: "square.fill") }.font(symbolFont) } }

struct Buttons: View {
    @State var value: Set<Int> = []
    let style: String
    static let names = ["plain label", "bordered", "borderedProminent", "bordered destructive", "borderless", "automatic", "borderedProminent, fixed red", "bordered, fixed red", "borderless, fixed red", "disclosure group", "menu", "toggle", "NavigationLink"]
    @ViewBuilder var rows: some View {
        Group {
            Symbol().tag(0)
            Button {} label: { Symbol() }.buttonStyle(.bordered).tag(1)
            Button {} label: { Symbol() }.buttonStyle(.borderedProminent).tag(2)
            Button(role: .destructive) {} label: { Symbol() }.buttonStyle(.bordered).tag(3)
            Button {} label: { Symbol() }.buttonStyle(.borderless).tag(4)
            Button {} label: { Symbol() }.tag(5)
        }
        Group {
            Button {} label: { Symbol() }.buttonStyle(.borderedProminent).listItemTint(.fixed(.red)).tag(6)
            Button {} label: { Symbol() }.buttonStyle(.bordered).listItemTint(.fixed(.red)).tag(7)
            Button {} label: { Symbol() }.buttonStyle(.borderless).listItemTint(.fixed(.red)).tag(8)
            DisclosureGroup { Text("x") } label: { Symbol() }.tag(9)
            Menu { Text("x") } label: { Symbol() }.tag(10)
            Toggle(isOn: .constant(false)) { Symbol() }.tag(11)
            NavigationLink(value: 1) { Symbol() }.tag(12)
        }
    }
    var body: some View { if style == "sidebar" { List(selection: $value) { rows }.listStyle(.sidebar) } else { List(selection: $value) { rows }.listStyle(.inset) } }
}
struct Item: Identifiable { let id: Int }
struct Cells: View {
    @State var value: Set<Int> = []
    var body: some View {
        Table([Item(id: 0), Item(id: 1), Item(id: 2)], selection: $value) {
            TableColumn("a") { (item: Item) in
                if item.id == 0 { Symbol() } else if item.id == 1 { Symbol().foregroundStyle(.green) } else { Symbol().listItemTint(.fixed(.red)) }
            }
        }
    }
}
struct Presenting: View {
    let style: String, sheet: Bool
    @State var shown = false
    var content: some View { HStack { Symbol(); Symbol().foregroundStyle(.green) }.padding(20).frame(width: 200, height: 100) }
    @ViewBuilder var row: some View {
        let text = Text("row").onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shown = true } }
        if sheet { text.sheet(isPresented: $shown) { content }.listItemTint(.fixed(.red)) } else { text.popover(isPresented: $shown) { content }.listItemTint(.fixed(.red)) }
    }
    var body: some View { if style == "sidebar" { List { row }.listStyle(.sidebar) } else { List { row }.listStyle(.inset) } }
}
func tables(_ v: NSView) -> [NSTableView] { (v as? NSTableView).map { [$0] } ?? [] + v.subviews.flatMap(tables) }
func spin(_ t: Double) {
    let end = Date(timeIntervalSinceNow: t)
    while Date() < end {
        if let e = NSApp.nextEvent(matching: .any, until: min(end, Date(timeIntervalSinceNow: 0.05)), inMode: .default, dequeue: true) { NSApp.sendEvent(e) }
    }
}
func open(_ name: String, _ content: some View, _ then: (NSWindow, NSTableView?) -> Void) {
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 300, height: 800), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: content)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    spin(1.5)
    print("== \(name)")
    then(window, tables(window.contentView!).first)
    window.close()
}

func colour(_ view: NSView) -> String {
    guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return "?" }
    view.cacheDisplay(in: view.bounds, to: rep)
    var counts: [String: Int] = [:]
    for x in 0..<rep.pixelsWide { for y in 0..<rep.pixelsHigh {
        guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), c.alphaComponent > 0.05 else { continue }
        counts[String(format: "%.2f %.2f %.2f a%.2f", c.redComponent, c.greenComponent, c.blueComponent, c.alphaComponent), default: 0] += 1
    } }
    return counts.filter { $0.value > 60 }.sorted { $0.value > $1.value }.prefix(3).map { "\($0.key) x\($0.value)" }.joined(separator: " | ")
}

setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.appearance = NSAppearance(named: .aqua)
app.finishLaunching()
print("Version", ProcessInfo.processInfo.operatingSystemVersionString)
for (name, c) in [("accent", NSColor.controlAccentColor), ("blue", .systemBlue), ("red", .systemRed), ("green", .systemGreen)] {
    let c = c.usingColorSpace(.sRGB)!; print(String(format: "\(name) %.2f %.2f %.2f", c.redComponent, c.greenComponent, c.blueComponent))
}
func rows(_ what: String, _ table: NSTableView) {
    print(" \(what)")
    for row in 0..<table.numberOfRows { if let view = table.rowView(atRow: row, makeIfNecessary: true) { print("  row \(row): \(colour(view))") } }
}
for style in ["inset", "sidebar"] {
    open("buttons, \(style)", Buttons(style: style)) { window, table in
        guard let table else { print("no table"); return }
        rows("no selection", table)
        table.selectAll(nil); window.makeFirstResponder(table); spin(1); rows("all selected, focused", table)
    }
}
print("cases in order: \(Buttons.names)")
open("table: plain, own green, item tint red", Cells()) { window, table in
    guard let table else { print("no table"); return }
    rows("no selection", table)
    table.selectAll(nil); window.makeFirstResponder(table); spin(1); rows("all selected, focused", table)
}
for style in ["inset", "sidebar"] { for sheet in [false, true] {
    open("\(sheet ? "sheet" : "popover") of a row with item tint red, \(style): plain, own green", Presenting(style: style, sheet: sheet)) { window, _ in
        spin(1.5)
        for other in NSApp.windows where other !== window && other.isVisible { if let view = other.contentView { print("  \(type(of: other)): \(colour(view))") } }
        if let attached = window.attachedSheet { window.endSheet(attached) }
        spin(0.5)
    }
} }
print("END")
