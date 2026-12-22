// focusable(), focusable(interactions:) and isFocused. FocusState requests and
// Tab move the focus; with keyboard access to all controls off, Tab skips an
// activate-only view and one with no interactions, which FocusState can still
// focus. A click still reaches onTapGesture attached outside focusable().
// The events are synthesized.
// Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    UserDefaults.standard.removeObject(forKey: "AppleKeyboardUIMode")
    print(failures == 0 ? "PASS: swiftui_gui_focusinteractions" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var focusedByName: [String: Bool] = [:]
var outerTaps = 0
var showOuterTap: () -> Void = {}
var setFocus: (Int) -> Void = { _ in }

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

struct Probe: View {
    let name: String
    let color: Color
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        let _ = (focusedByName[name] = isFocused)
        color.frame(width: 60, height: 60).background(Marker(name: name))
    }
}

struct Root: View {
    @State private var extra = false
    @FocusState private var focus: Int?

    var body: some View {
        VStack(spacing: 12) {
            Probe(name: "first", color: .red).focusable()
                .focused($focus, equals: 1)
            Probe(name: "second", color: .blue).focusable()
                .focused($focus, equals: 2)
            Probe(name: "activate", color: .green).focusable(interactions: .activate)
            Probe(name: "requested", color: .orange).focusable(interactions: [])
                .focused($focus, equals: 4)
            if extra {
                Probe(name: "outer", color: .yellow).focusable().onTapGesture { outerTaps += 1 }
            }
        }
        .padding()
        .onAppear {
            showOuterTap = { extra = true }
            setFocus = { focus = $0 }
        }
    }
}

struct FocusApp: App {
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

func click(_ name: String, in window: NSWindow) {
    guard let content = window.contentView,
          let marker = markers(in: content).first(where: { $0.name == name }) else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let location = marker.convert(NSPoint(x: marker.bounds.midX, y: marker.bounds.midY), to: nil)
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        eventNumber += 1
        guard let event = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime(), windowNumber: window.windowNumber, context: nil,
            eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        ) else {
            print("FAIL: no mouse event")
            exit(1)
        }
        window.sendEvent(event)
    }
}

func pressTab(in window: NSWindow) {
    guard let event = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime(),
        windowNumber: window.windowNumber, context: nil, characters: "\t",
        charactersIgnoringModifiers: "\t", isARepeat: false, keyCode: 48
    ) else {
        print("FAIL: no key event")
        exit(1)
    }
    window.sendEvent(event)
}

func only(_ name: String) -> Bool {
    ["first", "second", "activate", "requested"].allSatisfy { focusedByName[$0] == ($0 == name) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

UserDefaults.standard.set(0, forKey: "AppleKeyboardUIMode")

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible) else {
        print("FAIL: no window")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    // The first view has focus already: AppKit gives it to the first key view.
    setFocus(2)
    after(1) {
        check(only("second"), "a FocusState request focuses the second view")
        pressTab(in: window)
        after(1) {
            check(only("first"), "Tab skips the activate-only and the empty-set view")
            pressTab(in: window)
            after(1) {
                check(only("second"), "Tab moves the focus to the second view")
                setFocus(4)
                after(1) {
                    check(only("requested"), "a FocusState request focuses the empty-set view")
                    showOuterTap()
                    after(1) {
                        click("outer", in: window)
                        after(1) {
                            check(outerTaps == 1, "a click runs onTapGesture outside focusable()")
                            finish()
                        }
                    }
                }
            }
        }
    }
}

FocusApp.main()
