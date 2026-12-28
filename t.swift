// The colour of a label's symbol in SwiftUI lists. Public API only.
import AppKit
import SwiftUI

let symbolFont = Font.system(size: 26)
struct Symbol: View { var body: some View { Label { Text(verbatim: " ") } icon: { Image(systemName: "square.fill") }.font(symbolFont) } }
struct Cases: View {
    static let names = ["plain", "fixed red", "preferred red", "monochrome", "item tint nil", "fixed red, own tint purple", "fixed red, foregroundStyle purple", "own tint purple", "foregroundStyle purple", "in stack, fixed red", "icon only, fixed red", "titleAndIcon, fixed red", "bare image, fixed red", "button, fixed red", "fixed red on section row", "disabled, fixed red"]
    @ViewBuilder var body: some View {
        Group {
            Symbol().tag(0)
            Symbol().listItemTint(.fixed(.red)).tag(1)
            Symbol().listItemTint(.preferred(.red)).tag(2)
            Symbol().listItemTint(.monochrome).tag(3)
            Symbol().listItemTint(nil as Color?).tag(4)
            Symbol().tint(.purple).listItemTint(.fixed(.red)).tag(5)
            Symbol().foregroundStyle(.purple).listItemTint(.fixed(.red)).tag(6)
            Symbol().tint(.purple).tag(7)
            Symbol().foregroundStyle(.purple).tag(8)
        }
        Group {
            HStack { Symbol() }.listItemTint(.fixed(.red)).tag(9)
            Symbol().labelStyle(.iconOnly).listItemTint(.fixed(.red)).tag(10)
            Symbol().labelStyle(.titleAndIcon).listItemTint(.fixed(.red)).tag(11)
            Image(systemName: "square.fill").font(symbolFont).listItemTint(.fixed(.red)).tag(12)
            Button {} label: { Symbol() }.buttonStyle(.plain).listItemTint(.fixed(.red)).tag(13)
        }
        Section { Symbol().tag(14) }.listItemTint(.fixed(.red))
        Symbol().disabled(true).listItemTint(.fixed(.red)).tag(15)
    }
}
struct Lists: View {
    @State var value: Set<Int> = []
    let style: String
    let tint: Color?
    @ViewBuilder var body: some View {
        let list = List(selection: $value) { Cases() }.tint(tint)
        switch style {
        case "sidebar": list.listStyle(.sidebar)
        case "plain": list.listStyle(.plain)
        case "inset": list.listStyle(.inset)
        case "bordered": list.listStyle(.bordered)
        default: list
        }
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
let accent = NSColor.controlAccentColor.usingColorSpace(.sRGB)!
print(String(format: "accent %.2f %.2f %.2f", accent.redComponent, accent.greenComponent, accent.blueComponent))
for style in ["default", "sidebar", "plain", "inset", "bordered"] {
    for tint in [nil, Color.green] as [Color?] {
        open("\(style), list tint \(tint == nil ? "none" : "green")", Lists(style: style, tint: tint)) { window, table in
            guard let table else { print("no table"); return }
            func rows(_ what: String, _ only: [Int]? = nil) {
                print(" \(what)")
                var item = 0
                for row in 0..<table.numberOfRows {
                    guard let view = table.rowView(atRow: row, makeIfNecessary: true) else { continue }
                    if let only, !only.contains(row) { continue }
                    print("  row \(row): \(colour(view))"); item += 1
                }
            }
            rows("no selection")
            if tint == nil, style == "sidebar" || style == "default" {
                table.selectRowIndexes([0, 1, 2, 3, 8], byExtendingSelection: false)
                window.makeFirstResponder(table); spin(1); rows("selected, focused", [0, 1, 2, 3, 8])
                window.makeFirstResponder(nil); spin(1); rows("selected, not focused", [0, 1, 2, 3, 8])
            }
        }
    }
}
print("cases in order: \(Cases.names)")
struct Outside: View { var body: some View { Symbol() } }
for (name, view) in [("label outside a list", AnyView(Outside())), ("outside, tint green", AnyView(Outside().tint(.green))), ("outside, item tint red", AnyView(Outside().listItemTint(.red)))] {
    open(name, view) { window, _ in print("  \(colour(window.contentView!))") }
}
print("END")
