// A ColorPicker: the program clicks its well, which opens the color panel, then
// sets a color on the panel (the panel's own controls are not driven) and prints
// the components that reach the binding. A bound value changed by the program
// must not be overwritten by the panel left open. Take a screenshot at
// "info: screenshot now": a label and a red well. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_color_picker" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var picked = Color(red: 1, green: 0, blue: 0)
var writes = 0
var changeFromOutside: () -> Void = {}

func describe(_ color: Color) -> String {
    let color = NSColor(color)
    return [color.redComponent, color.greenComponent, color.blueComponent, color.alphaComponent]
        .map { String(Int(($0 * 100).rounded())) }
        .joined(separator: " ")
}

struct Root: View {
    @State private var color = picked

    var body: some View {
        ColorPicker("Tint", selection: Binding(
            get: { color },
            set: { color = $0; picked = $0; writes += 1 }
        ), supportsOpacity: false)
        .padding()
        .onAppear { changeFromOutside = { color = Color(red: 0, green: 1, blue: 0) } }
    }
}

struct PickerApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func well(in view: NSView) -> NSColorWell? {
    (view as? NSColorWell) ?? view.subviews.lazy.compactMap { well(in: $0) }.first
}

/// Clicks the middle of the view. The well waits for the release itself, so it is queued first.
func click(_ view: NSView) {
    guard let window = view.window else {
        print("FAIL: no window")
        exit(1)
    }
    let location = view.convert(NSPoint(x: view.bounds.midX, y: view.bounds.midY), to: nil)
    let events = [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated().compactMap { number, type in
        NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime(), windowNumber: window.windowNumber, context: nil,
            eventNumber: number + 1, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        )
    }
    guard events.count == 2 else {
        print("FAIL: no mouse event")
        exit(1)
    }
    NSApp.postEvent(events[1], atStart: false)
    window.sendEvent(events[0])
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let colorWell = well(in: content) else {
        print("FAIL: no color well")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        print("info: screenshot now")
        after(5) {
            click(colorWell)
            after(2) {
                check(colorWell.isActive(), "a click activates the well")
                check(writes == 0, "opening the panel writes nothing (\(writes))")
                NSColorPanel.shared.color = NSColor.blue
                after(1) {
                    print("info: components \(describe(picked))")
                    check(writes == 1, "the panel's color reaches the binding once (\(writes))")
                    changeFromOutside()
                    after(1) {
                        check(!colorWell.isActive(), "an outside change deactivates the well")
                        NSColorPanel.shared.color = NSColor.red
                        after(1) {
                            check(writes == 1, "the open panel does not write after it (\(writes))")
                            finish()
                        }
                    }
                }
            }
        }
    }
}

PickerApp.main()
