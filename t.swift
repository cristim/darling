// Which clicks and keys in a SwiftUI list write the selection. Public API only.
import AppKit
import SwiftUI

final class Log { static var writes: [String] = [] }

struct Optional1: View {
    @State var value: Int? = 1
    let style: Int
    var body: some View {
        let list = List(selection: Binding(get: { value }, set: { Log.writes.append("\($0.map(String.init) ?? "nil")"); value = $0 })) {
            ForEach(0..<4, id: \.self) { Text("Row \($0)") }
        }
        if style == 0 { list.listStyle(.sidebar) } else { list }
    }
}
struct Required: View {
    @State var value = 1
    var body: some View {
        List(selection: Binding(get: { value }, set: { Log.writes.append("\($0)"); value = $0 })) {
            ForEach(0..<4, id: \.self) { Text("Row \($0)") }
        }
    }
}
struct Several: View {
    @State var value: Set<Int> = [1]
    var body: some View {
        List(selection: Binding(get: { value }, set: { Log.writes.append("\($0.sorted())"); value = $0 })) {
            ForEach(0..<4, id: \.self) { Text("Row \($0)") }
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
    click(2); report("click on row 2 again")
    click(2, .shift); report("shift click on row 2")
    key(125, NSDownArrowFunctionKey); report("down arrow")
    key(125, NSDownArrowFunctionKey); report("down arrow at the last row")
    click(3, .command); report("command click on row 3")
    click(3, .command); report("command click on row 3 again")
    window.close()
}

NSApplication.shared.setActivationPolicy(.regular)
NSApp.finishLaunching()
print(ProcessInfo.processInfo.operatingSystemVersionString)
show("optional, sidebar", Optional1(style: 0))
show("optional, automatic", Optional1(style: 1))
show("required", Required())
show("set", Several())
print("END")
