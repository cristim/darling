// Sizes, colours and prominence of the rows of SwiftUI lists. Public API only.
import AppKit
import SwiftUI

final class Log { static var lines: [String: String] = [:] }
func f(_ v: CGFloat) -> String { String(format: "%.1f", v) }

struct Mark: View {
    let name: String
    @Environment(\.backgroundProminence) var prominence
    @Environment(\.defaultMinListRowHeight) var minRow
    @Environment(\.defaultMinListHeaderHeight) var minHeader
    @Environment(\.controlSize) var size
    var body: some View {
        GeometryReader { g in
            let r = g.frame(in: .global)
            let _ = (Log.lines[name] = "x \(f(r.minX)) y \(f(r.minY)) w \(f(r.width)) h \(f(r.height)) increased \(prominence == .increased) minRow \(f(minRow)) minHeader \(minHeader.map(f) ?? "nil") size \(size)")
            Color.clear
        }
    }
}

struct Rows: View {
    var body: some View {
        List {
            Color.clear.frame(height: 30).background(Mark(name: "0 tall 30"))
            Color.clear.frame(height: 30).background(Mark(name: "1 tall 30, insets 3 10 4 5")).listRowInsets(EdgeInsets(top: 3, leading: 10, bottom: 4, trailing: 5))
            Color.clear.frame(height: 30).background(Mark(name: "2 tall 30, insets 0")).listRowInsets(EdgeInsets())
            Color.clear.frame(height: 30).background(Mark(name: "3 tall 30, insets nil")).listRowInsets(nil)
            Text("a").background(Mark(name: "4 text, insets 0")).listRowInsets(EdgeInsets())
            Text("a").background(Mark(name: "5 text, insets 20 0 20 0")).listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            Color.clear.frame(height: 30).background(Mark(name: "6 tall 30, row background")).listRowBackground(Color.red.background(Mark(name: "6 the background")))
            Color.clear.frame(height: 20).background(Mark(name: "7 tall 20"))
            Text("Two\nlines").background(Mark(name: "8 two lines"))
            Text("Two\nlines").lineLimit(2).background(Mark(name: "9 two lines, limit 2"))
        }
    }
}

struct Outside: View { var body: some View { Text("outside").background(Mark(name: "outside a list")) } }

func tables(_ v: NSView) -> [NSTableView] { (v as? NSTableView).map { [$0] } ?? [] + v.subviews.flatMap(tables) }
func spin(_ t: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: t)) }

// The colours that a text drawn on the row consists of: the most frequent one and the one that differs most from it.
func colours(_ view: NSView, _ rect: NSRect) -> String {
    guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return "no bitmap" }
    view.cacheDisplay(in: view.bounds, to: rep)
    let s = CGFloat(rep.pixelsWide) / view.bounds.width
    var count: [String: Int] = [:], values: [String: [CGFloat]] = [:]
    for y in stride(from: Int(rect.minY * s), to: Int(rect.maxY * s), by: 1) {
        for x in stride(from: Int(rect.minX * s), to: Int(rect.maxX * s), by: 1) {
            guard x >= 0, y >= 0, x < rep.pixelsWide, y < rep.pixelsHigh, let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
            let v = [c.redComponent, c.greenComponent, c.blueComponent, c.alphaComponent]
            let k = v.map { String(format: "%.2f", $0) }.joined(separator: ",")
            count[k, default: 0] += 1; values[k] = v
        }
    }
    guard let back = count.max(by: { $0.value < $1.value })?.key, let b = values[back] else { return "nothing" }
    var far = back, most: CGFloat = -1
    for (k, v) in values {
        var d: CGFloat = 0
        for i in 0..<4 { d += abs(v[i] - b[i]) }
        if d > most { most = d; far = k }
    }
    return "background \(back) text \(far)"
}

// Reports itself as the key window, for a machine where no app gets active.
final class KeyWindow: NSWindow {
    override var isKeyWindow: Bool { true }
    override var isMainWindow: Bool { true }
}

func show(_ name: String, _ content: some View, focus: Bool) {
    Log.lines = [:]
    let window = (CommandLine.arguments.contains("fake") ? KeyWindow.self : NSWindow.self).init(contentRect: NSRect(x: 100, y: 100, width: 300, height: 420), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    let host = NSHostingView(rootView: content)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    spin(1)
    let table = tables(host).first
    window.makeFirstResponder(focus ? table : nil)
    spin(1)
    print("== \(name), focus \(focus): key \(window.isKeyWindow) active \(NSApp.isActive) table is first responder \(table != nil && window.firstResponder === table)")
    for k in Log.lines.keys.sorted() { print("  \(k): \(Log.lines[k]!)") }
    if let table {
        print("  table: row height \(f(table.rowHeight)) spacing \(f(table.intercellSpacing.width))x\(f(table.intercellSpacing.height)) style \(table.effectiveStyle.rawValue) size style \(table.effectiveRowSizeStyle.rawValue)")
        for i in 0..<table.numberOfRows {
            let r = host.convert(table.rect(ofRow: i), from: table)
            let row = table.rowView(atRow: i, makeIfNecessary: false)
            print("  row \(i): y \(f(host.isFlipped ? r.minY : host.bounds.height - r.maxY)) h \(f(r.height)) selected \(row?.isSelected ?? false) emphasized \(row?.isEmphasized ?? false) \(i == 1 || i == 2 || i == 3 ? colours(host, NSRect(x: 24, y: host.isFlipped ? r.minY + 4 : host.bounds.height - r.maxY + 4, width: 70, height: r.height - 8)) : "")")
        }
    } else { print("  no table") }
    window.close()
}

NSApplication.shared.setActivationPolicy(.regular)
NSApp.appearance = NSAppearance(named: .aqua)
print(ProcessInfo.processInfo.operatingSystemVersionString)
print("arguments \(CommandLine.arguments.dropFirst())")
show("sidebar", Rows().listStyle(.sidebar), focus: false)
show("plain", Rows().listStyle(.plain), focus: false)
show("inset", Rows().listStyle(.inset), focus: false)
show("automatic", Rows(), focus: false)
show("plain, minimum 50", Rows().listStyle(.plain).environment(\.defaultMinListRowHeight, 50), focus: false)
show("plain, minimum 10", Rows().listStyle(.plain).environment(\.defaultMinListRowHeight, 10), focus: false)
show("no list", Outside(), focus: false)
print("END")
