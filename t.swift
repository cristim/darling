// Headers and footers of SwiftUI lists. Public API only.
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
            Section {
                Text("Row").background(Mark(name: "a1 row"))
            } header: {
                Text("Header").background(Mark(name: "a0 header"))
            } footer: {
                Text("Footer").background(Mark(name: "a2 footer"))
            }
            Section {
                Text("Row").background(Mark(name: "b1 row"))
                Text("Row").background(Mark(name: "b2 row"))
            } header: {
                Text("Header").background(Mark(name: "b0 header"))
            }
            Section {
                Text("Row").background(Mark(name: "c1 row"))
            }
            Section {
            } header: {
                Text("Header").background(Mark(name: "d0 header of an empty section"))
            }
            Section {
                Text("Row").background(Mark(name: "e1 row"))
            } header: {
                Color.clear.frame(height: 40).background(Mark(name: "e0 tall header 40"))
            }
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
            print("  row \(i): y \(f(host.isFlipped ? r.minY : host.bounds.height - r.maxY)) h \(f(r.height)) selected \(row?.isSelected ?? false) emphasized \(row?.isEmphasized ?? false) group \(row?.isGroupRowStyle ?? false) \(colours(host, NSRect(x: 4, y: host.isFlipped ? r.minY + 2 : host.bounds.height - r.maxY + 2, width: 90, height: r.height - 4)))")
        }
    } else { print("  no table") }
    window.close()
}

NSApplication.shared.setActivationPolicy(.regular)
NSApp.appearance = NSAppearance(named: .aqua)
print(ProcessInfo.processInfo.operatingSystemVersionString)
print("arguments \(CommandLine.arguments.dropFirst())")
for text in ["Header", "Footer"] {
    for size in [10, 11, 12, 13, 15, 17] as [CGFloat] {
        for (name, weight) in [("regular", .regular), ("medium", .medium), ("semibold", .semibold), ("bold", .bold)] as [(String, NSFont.Weight)] {
            let s = NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight)]).size()
            print("width of \(text) \(size) \(name): \(f(s.width)) x \(f(s.height))")
        }
    }
}
show("automatic", Rows(), focus: false)
show("inset", Rows().listStyle(.inset), focus: false)
show("plain", Rows().listStyle(.plain), focus: false)
show("bordered", Rows().listStyle(.bordered), focus: false)
show("sidebar", Rows().listStyle(.sidebar), focus: false)
show("inset, header minimum 50", Rows().listStyle(.inset).environment(\.defaultMinListHeaderHeight, 50), focus: false)
print("END")
