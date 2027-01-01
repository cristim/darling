// When does a faded SwiftUI view or control still take a click and the wheel? Public API, our own views and text.
import AppKit
import SwiftUI

final class Seen {
    var control = false
    var below = false
    var on = false
    var value = 0.0
    var coverFrame = CGRect.zero
}

final class Target: NSObject {
    let action: () -> Void
    init(_ action: @escaping () -> Void) { self.action = action }
    @objc func pressed() { action() }
}

struct PushButton: NSViewRepresentable {
    let action: () -> Void
    func makeCoordinator() -> Target { Target(action) }
    func makeNSView(context: Context) -> NSButton {
        NSButton(title: "press", target: context.coordinator, action: #selector(Target.pressed))
    }
    func updateNSView(_ nsView: NSButton, context: Context) {}
}

enum Control: String, CaseIterable { case button, toggle, slider, textField, tapColor, nsButton }
enum Below: String { case nothing, button, nsButton, scroll }
enum Top { case nothing, control(Control), color, text }

@MainActor func controlView(_ kind: Control, _ seen: Seen) -> AnyView {
    switch kind {
    case .button:
        return AnyView(Button(action: { seen.control = true }) { Color.orange.frame(width: 200, height: 60) }
            .buttonStyle(.plain))
    case .toggle:
        let on = Binding<Bool>(get: { seen.on }, set: { seen.on = $0; seen.control = true })
        return AnyView(Toggle("", isOn: on).labelsHidden())
    case .slider:
        let value = Binding<Double>(get: { seen.value }, set: { seen.value = $0; seen.control = true })
        return AnyView(Slider(value: value, in: 0...1).frame(width: 200))
    case .textField:
        return AnyView(TextField("", text: .constant("our text")).frame(width: 200))
    case .tapColor:
        return AnyView(Color.red.frame(width: 200, height: 60).onTapGesture { seen.control = true })
    case .nsButton:
        return AnyView(PushButton(action: { seen.control = true }).frame(width: 200, height: 60))
    }
}

struct Report: View {
    let seen: Seen
    var body: some View {
        GeometryReader { proxy in
            Color.clear.onAppear { seen.coverFrame = proxy.frame(in: .global) }
        }
    }
}

struct Root: View {
    let top: Top
    let below: Below
    let opacity: Double
    let seen: Seen

    @ViewBuilder var lower: some View {
        switch below {
        case .nothing:
            EmptyView()
        case .button:
            Button(action: { seen.below = true }) { Color.blue.frame(width: 300, height: 240) }
                .buttonStyle(.plain)
        case .nsButton:
            PushButton(action: { seen.below = true }).frame(width: 300, height: 240)
        case .scroll:
            ScrollView {
                Color.blue.frame(width: 300, height: 1000).onTapGesture { seen.below = true }
            }
            .frame(width: 300, height: 240)
        }
    }

    var upper: AnyView {
        switch top {
        case .nothing: return AnyView(EmptyView())
        case .control(let kind): return controlView(kind, seen)
        case .color: return AnyView(Color.red.background(Report(seen: seen)))
        case .text:
            return AnyView(Text("MMMMM").font(.system(size: 60)).background(Report(seen: seen)))
        }
    }

    var body: some View {
        ZStack {
            lower
            // The view's opacity, not a color's alpha.
            upper.opacity(opacity)
        }
        .frame(width: 300, height: 240)
    }
}

@MainActor func pump(_ seconds: TimeInterval) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        if let event = NSApp.nextEvent(matching: .any, until: Date(timeIntervalSinceNow: 0.02), inMode: .default, dequeue: true) {
            NSApp.sendEvent(event)
        }
    }
}

@MainActor func findScrollView(_ view: NSView) -> NSScrollView? {
    if let scroll = view as? NSScrollView, scroll.documentView.map({ $0.frame.height > 500 }) ?? false { return scroll }
    for subview in view.subviews {
        if let found = findScrollView(subview) { return found }
    }
    return nil
}

@MainActor func withWindow(_ root: Root, _ body: (NSWindow) -> Void) {
    let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 300, height: 240), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: root)
    window.setContentSize(NSSize(width: 300, height: 240))
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    window.contentView!.layoutSubtreeIfNeeded()
    pump(0.5)
    body(window)
    window.orderOut(nil)
    window.close()
    pump(0.1)
}

var eventNumber = 0

// Real events, through the application's queue.
@MainActor func click(_ window: NSWindow, _ point: NSPoint) {
    eventNumber += 1
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        let event = NSEvent.mouseEvent(
            with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber, clickCount: 1,
            pressure: type == .leftMouseDown ? 1 : 0)!
        NSApp.postEvent(event, atStart: false)
    }
    pump(0.5)
}

@MainActor func wheel(_ window: NSWindow, _ point: NSPoint) {
    let screen = window.convertPoint(toScreen: point)
    let event = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: -40, wheel2: 0, wheel3: 0)!
    event.location = CGPoint(x: screen.x, y: NSScreen.screens[0].frame.height - screen.y)
    CGWarpMouseCursorPosition(event.location)
    pump(0.1)
    event.post(tap: .cghidEventTap)
    pump(0.5)
}

@MainActor func yn(_ value: Bool) -> String { value ? "yes" : "no" }

@MainActor func measure(_ section: String, _ top: Top, _ name: String, _ below: Below, _ opacity: Double) {
    // The slider starts at its left end, so the click is right of the middle for every case.
    let point = NSPoint(x: 190, y: 120)
    var line = "s=\(section) top=\(name) below=\(below.rawValue) opacity=\(opacity)"
    let seen = Seen()
    withWindow(Root(top: top, below: below, opacity: opacity, seen: seen)) { window in
        let content = window.contentView!
        let hit = content.superview!.hitTest(point)
        let answer: String
        if let hit {
            if hit === content {
                answer = "hostingView"
            } else if let scroll = findScrollView(content), hit.isDescendant(of: scroll) {
                answer = "inScroll"
            } else {
                answer = hit.isDescendant(of: content) ? "subview" : "outsideContent"
            }
        } else {
            answer = "nil"
        }
        line += " hit=\(answer) key=\(yn(window.isKeyWindow))"
        window.makeFirstResponder(nil)
        pump(0.1)
        click(window, point)
        var reacted = seen.control
        if case .control(.textField) = top { reacted = window.firstResponder is NSText }
        if case .control = top { line += " topReacts=\(yn(reacted))" }
        if below != .nothing { line += " belowClicked=\(yn(seen.below))" }
        switch top {
        case .color, .text:
            let frame = seen.coverFrame
            let onCover = frame.contains(CGPoint(x: point.x, y: 240 - point.y))
            line += " click=\(Int(point.x)),\(Int(240 - point.y)) cover=\(Int(frame.minX)),\(Int(frame.minY)),\(Int(frame.width))x\(Int(frame.height)) onCover=\(yn(onCover))"
        default:
            break
        }
    }
    if below == .scroll {
        withWindow(Root(top: top, below: below, opacity: opacity, seen: Seen())) { window in
            if let scroll = findScrollView(window.contentView!) {
                let before = scroll.contentView.bounds.origin.y
                wheel(window, point)
                line += " wheelScrolls=\(yn(abs(scroll.contentView.bounds.origin.y - before) > 0.5))"
            } else {
                line += " wheelScrolls=noScrollView"
            }
        }
    }
    print(line)
}

@MainActor func run() {
    setvbuf(stdout, nil, _IOLBF, 0)
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()
    pump(1)
    let probe = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 10, height: 10), styleMask: [.titled], backing: .buffered, defer: true)
    print("trusted-for-posting=\(CGPreflightPostEventAccess()) windowOpaque=\(probe.isOpaque) windowAlpha=\(probe.alphaValue) (the hosting view is the content view, no layer settings)")

    // Controls of the harness.
    for below in [Below.button, .nsButton, .scroll] {
        measure("control", .nothing, "none", below, 1)
    }
    for control in Control.allCases {
        for opacity in [0.001, 0.01, 0.1, 0.3, 0.5, 0.7, 1] {
            measure("alone", .control(control), control.rawValue, .nothing, opacity)
        }
    }
    for control in Control.allCases {
        for below in [Below.button, .scroll] {
            for opacity in [0.3, 0.5, 1] {
                measure("above", .control(control), control.rawValue, below, opacity)
            }
        }
    }
    for (top, name) in [(Top.color, "color"), (Top.text, "text")] {
        for below in [Below.nothing, .button, .nsButton, .scroll] {
            for opacity in [0.01, 0.3, 0.5, 0.6, 0.7, 1] {
                measure("cover", top, name, below, opacity)
            }
        }
    }
    print("done")
}

MainActor.assumeIsolated { run() }
