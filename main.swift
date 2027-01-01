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

enum Wrap: String, CaseIterable { case none, geometryGroup, compositingGroup, geometryGroupAllowed, stackInGeometryGroup }

struct Root: View {
    let wrap: Wrap
    let seen: Seen

    var button: some View { PushButton(action: { seen.control = true }).frame(width: 200, height: 60) }

    var wrapped: AnyView {
        switch wrap {
        case .none: return AnyView(button)
        case .geometryGroup: return AnyView(button.geometryGroup())
        case .compositingGroup: return AnyView(button.compositingGroup())
        case .geometryGroupAllowed: return AnyView(button.geometryGroup().allowsHitTesting(true))
        case .stackInGeometryGroup:
            return AnyView(VStack(spacing: 0) { Text("our text"); button }.geometryGroup())
        }
    }

    var body: some View {
        ZStack { wrapped }.frame(width: 300, height: 240)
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

@MainActor func yn(_ value: Bool) -> String { value ? "yes" : "no" }

@MainActor func findButton(_ view: NSView) -> NSButton? {
    if let button = view as? NSButton { return button }
    for subview in view.subviews {
        if let found = findButton(subview) { return found }
    }
    return nil
}

@MainActor func run() {
    setvbuf(stdout, nil, _IOLBF, 0)
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()
    pump(1)
    print("trusted-for-posting=\(CGPreflightPostEventAccess())")
    for wrap in Wrap.allCases {
        let seen = Seen()
        withWindow(Root(wrap: wrap, seen: seen)) { window in
            let content = window.contentView!
            guard let button = findButton(content) else { print("case=\(wrap.rawValue) noButton"); return }
            let point = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: nil)
            let hit = content.superview!.hitTest(point)
            click(window, point)
            print("case=\(wrap.rawValue) hit=\(hit === button ? "button" : hit === content ? "hostingView" : "other") clicked=\(yn(seen.control))")
        }
    }
    print("done")
}

MainActor.assumeIsolated { run() }
