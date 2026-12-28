// Whether a list takes the focus and selects when its rows handle the click themselves. Public API only.
import AppKit
import SwiftUI

final class Log { static var writes: [String] = [] }

struct Rows: View {
    @State var value: Int? = 1
    let kind: String
    var body: some View {
        List(selection: Binding(get: { value }, set: { Log.writes.append("list \($0.map(String.init) ?? "nil")"); value = $0 })) {
            ForEach(0..<4, id: \.self) { i in row(i).tag(i as Int?) }
        }.listStyle(.sidebar)
    }
    func act(_ i: Int) { Log.writes.append("row \(i)"); if kind.contains("selects") { value = i } }
    @ViewBuilder func row(_ i: Int) -> some View {
        let label = Label("Row \(i)", systemImage: "star").frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        if kind.contains("simultaneous") { label.simultaneousGesture(TapGesture().onEnded { act(i) }) }
        else if kind.contains("tap") { label.onTapGesture { act(i) } }
        else if kind.contains("button") { Button { act(i) } label: { label }.buttonStyle(.plain) }
        else if kind.contains("link") { NavigationLink(value: i) { label } }
        else { label }
    }
}

func tables(_ v: NSView) -> [NSTableView] { (v as? NSTableView).map { [$0] } ?? [] + v.subviews.flatMap(tables) }
func spin(_ t: Double) {
    let end = Date(timeIntervalSinceNow: t)
    while Date() < end {
        if let e = NSApp.nextEvent(matching: .any, until: min(end, Date(timeIntervalSinceNow: 0.05)), inMode: .default, dequeue: true) { NSApp.sendEvent(e) }
    }
}

func show(_ name: String, _ content: some View) {
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 300, height: 400), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: content)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    spin(1)
    guard let table = tables(window.contentView!).first else { print("== \(name): no table"); return }
    window.makeFirstResponder(nil)
    spin(0.5)
    print("== \(name): key \(window.isKeyWindow) active \(NSApp.isActive)")
    func report(_ what: String) {
        let rows = table.selectedRowIndexes.map { "\($0) emphasized \(table.rowView(atRow: $0, makeIfNecessary: false)?.isEmphasized ?? false)" }
        print("  \(what): writes \(Log.writes) selected rows \(rows) table is first responder \(window.firstResponder === table)")
        Log.writes = []
    }
    func click(_ row: Int, _ flags: NSEvent.ModifierFlags = []) {
        let r = table.rect(ofRow: row), p = table.convert(NSPoint(x: r.minX + 60, y: r.midY), to: nil)
        for t in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            NSApp.postEvent(NSEvent.mouseEvent(with: t, location: p, modifierFlags: flags, timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!, atStart: false)
        }
        spin(1.5)
    }
    func key(_ code: UInt16, _ s: Int) {
        let c = String(UnicodeScalar(s)!)
        for t in [NSEvent.EventType.keyDown, .keyUp] {
            NSApp.postEvent(NSEvent.keyEvent(with: t, location: .zero, modifierFlags: [.function, .numericPad], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil, characters: c, charactersIgnoringModifiers: c, isARepeat: false, keyCode: code)!, atStart: false)
        }
        spin(1)
    }
    report("start")
    click(1); report("click on the selected row 1")
    click(2); report("click on row 2")
    window.makeFirstResponder(nil); spin(0.3)
    click(2); report("focus removed, click on row 2 again")
    window.close()
}

NSApplication.shared.setActivationPolicy(.regular)
NSApp.finishLaunching()
print(ProcessInfo.processInfo.operatingSystemVersionString)
for k in ["plain", "tap", "tap selects", "simultaneous", "simultaneous selects", "button", "button selects", "link"] { show(k, Rows(kind: k)) }
print("END")
