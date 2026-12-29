// Whether a SwiftUI Picker writes an unchanged selection to its binding on macOS. Public API only.
import AppKit
import SwiftUI

final class Box {
    var value = 0
    var writes: [Int] = []
    var binding: Binding<Int> {
        Binding(
            get: { self.value },
            set: { newValue in
                self.writes.append(newValue)
                self.value = newValue
            }
        )
    }
}

func spin(_ t: Double) {
    let end = Date(timeIntervalSinceNow: t)
    while Date() < end {
        if let e = NSApp.nextEvent(matching: .any, until: min(end, Date(timeIntervalSinceNow: 0.05)), inMode: .default, dequeue: true) {
            NSApp.sendEvent(e)
        }
    }
}

func allViews<T: NSView>(_ root: NSView, as _: T.Type) -> [T] {
    var out: [T] = []
    if let match = root as? T { out.append(match) }
    for child in root.subviews { out.append(contentsOf: allViews(child, as: T.self)) }
    return out
}

func open(_ name: String, _ content: some View, _ body: (NSWindow) -> Void) {
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 320, height: 240), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: content)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    spin(0.6)
    print("== \(name)")
    body(window)
    window.close()
    spin(0.2)
}

func clickControl(_ view: NSView, in window: NSWindow, at localPoint: NSPoint) {
    let p = view.convert(localPoint, to: nil)
    let now = ProcessInfo.processInfo.systemUptime
    let down = NSEvent.mouseEvent(with: .leftMouseDown, location: p, modifierFlags: [], timestamp: now, windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1)!
    let up = NSEvent.mouseEvent(with: .leftMouseUp, location: p, modifierFlags: [], timestamp: now + 0.05, windowNumber: window.windowNumber, context: nil, eventNumber: 2, clickCount: 1, pressure: 0)!
    // Enqueue mouseUp before mouseDown so AppKit's modal tracking loop finds the release immediately.
    NSApp.postEvent(up, atStart: false)
    window.sendEvent(down)
    spin(0.3)
}

setvbuf(stdout, nil, _IONBF, 0)
DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("WATCHDOG TIMEOUT")
    _exit(2)
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.finishLaunching()
print("Version", ProcessInfo.processInfo.operatingSystemVersionString)

do {
    let box = Box()
    open("segmented", Picker("Choice", selection: box.binding) {
        Text("Zero").tag(0)
        Text("One").tag(1)
    }.pickerStyle(.segmented).padding(20)) { window in
        let segs = allViews(window.contentView!, as: NSSegmentedControl.self)
        print("  segmented controls: \(segs.count)")
        if let seg = segs.first {
            let b = seg.bounds
            let p0 = NSPoint(x: b.width * 0.25, y: b.midY)
            let p1 = NSPoint(x: b.width * 0.75, y: b.midY)
            clickControl(seg, in: window, at: p0)
            print("  after click 0 (same): value=\(box.value) writes=\(box.writes)")
            clickControl(seg, in: window, at: p1)
            print("  after click 1 (new):  value=\(box.value) writes=\(box.writes)")
            clickControl(seg, in: window, at: p1)
            print("  after click 1 (same): value=\(box.value) writes=\(box.writes)")
        }
    }
}

do {
    let box = Box()
    open("radioGroup", Picker("Choice", selection: box.binding) {
        Text("Zero").tag(0)
        Text("One").tag(1)
    }.pickerStyle(.radioGroup).padding(20)) { window in
        let buttons = allViews(window.contentView!, as: NSButton.self)
        print("  radio buttons: \(buttons.map(\.title))")
        if buttons.count >= 2 {
            buttons[0].performClick(nil); spin(0.3)
            print("  after performClick 0 (same): value=\(box.value) writes=\(box.writes)")
            buttons[1].performClick(nil); spin(0.3)
            print("  after performClick 1 (new):  value=\(box.value) writes=\(box.writes)")
            buttons[1].performClick(nil); spin(0.3)
            print("  after performClick 1 (same): value=\(box.value) writes=\(box.writes)")
        }
    }
}

do {
    let box = Box()
    open("menu", Picker("Choice", selection: box.binding) {
        Text("Zero").tag(0)
        Text("One").tag(1)
    }.pickerStyle(.menu).padding(20)) { window in
        let popups = allViews(window.contentView!, as: NSPopUpButton.self)
        print("  popup buttons: \(popups.count)")
        if let popup = popups.first, let menu = popup.menu {
            print("  menu items: \(menu.items.map(\.title))")
            menu.performActionForItem(at: 0); spin(0.3)
            print("  after menu item 0 (same): value=\(box.value) writes=\(box.writes)")
            menu.performActionForItem(at: 1); spin(0.3)
            print("  after menu item 1 (new):  value=\(box.value) writes=\(box.writes)")
            menu.performActionForItem(at: 1); spin(0.3)
            print("  after menu item 1 (same): value=\(box.value) writes=\(box.writes)")
        }
    }
}

print("END")
_exit(0)
