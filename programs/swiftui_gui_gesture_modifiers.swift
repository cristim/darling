// A command click, a shift click and a plain click on one rectangle: each must
// reach only its own action. The clicks are synthesized. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var plain = 0
var command = 0
var shift = 0

/// Marks where a SwiftUI view is, without taking its clicks.
final class MarkerView: NSView {
    var name = ""
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

struct Marker: NSViewRepresentable {
    let name: String

    func makeNSView(context: Context) -> MarkerView {
        let view = MarkerView(frame: .zero)
        view.name = name
        return view
    }

    func updateNSView(_ view: MarkerView, context: Context) {}
}

struct Root: View {
    var body: some View {
        Color.blue
            .frame(width: 200, height: 200)
            .background(Marker(name: "rectangle"))
            .gesture(TapGesture().modifiers(.command).onEnded { command += 1 })
            .gesture(TapGesture().modifiers(.shift).onEnded { shift += 1 })
            .onTapGesture { plain += 1 }
    }
}

struct ModifiersApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

var eventNumber = 0

/// Presses and releases in the middle of the marked view, through its window.
func click(_ name: String, in content: NSView, modifiers: NSEvent.ModifierFlags = []) {
    guard let window = content.window, let marker = markers(in: content).first(where: { $0.name == name }) else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let location = marker.convert(NSPoint(x: marker.bounds.midX, y: marker.bounds.midY), to: nil)
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        eventNumber += 1
        guard let event = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: modifiers,
            timestamp: ProcessInfo.processInfo.systemUptime(), windowNumber: window.windowNumber, context: nil,
            eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        ) else {
            print("FAIL: no mouse event")
            exit(1)
        }
        window.sendEvent(event)
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        click("rectangle", in: content)
        after(1) {
            check(plain == 1 && command == 0 && shift == 0, "plain click: plain=\(plain) command=\(command) shift=\(shift)")
            click("rectangle", in: content, modifiers: .command)
            after(1) {
                check(plain == 1 && command == 1 && shift == 0, "command click: plain=\(plain) command=\(command) shift=\(shift)")
                click("rectangle", in: content, modifiers: .shift)
                after(1) {
                    check(plain == 1 && command == 1 && shift == 1, "shift click: plain=\(plain) command=\(command) shift=\(shift)")
                    print(failures == 0 ? "PASS: swiftui_gui_gesture_modifiers" : "FAIL: \(failures) check(s)")
                    exit(failures == 0 ? 0 : 1)
                }
            }
        }
    }
}

ModifiersApp.main()
