// Does a platform view that is larger than its clip still take clicks and the wheel in the cut-off part?
// Public API, our own views and text.
import AppKit
import SwiftUI

final class Seen {
    var cover = 0
    var swiftUI = 0
    var nsButton = 0
}

final class Target: NSObject {
    let action: () -> Void
    init(_ action: @escaping () -> Void) { self.action = action }
    @objc func pressed() { action() }
}

struct PushButton: NSViewRepresentable {
    var name = "neighbour"
    let action: () -> Void
    func makeCoordinator() -> Target { Target(action) }
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton(title: "press", target: context.coordinator, action: #selector(Target.pressed))
        // A square bezel fills the whole frame, so the whole frame is the button.
        button.bezelStyle = .regularSquare
        button.identifier = NSUserInterfaceItemIdentifier(name)
        return button
    }
    func updateNSView(_ nsView: NSButton, context: Context) {}
}

struct Plain: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.identifier = NSUserInterfaceItemIdentifier("cover")
        return view
    }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

final class DownView: NSView {
    var down: () -> Void = {}
    override func mouseDown(with event: NSEvent) { down() }
}

struct Down: NSViewRepresentable {
    let action: () -> Void
    func makeNSView(context: Context) -> DownView {
        let view = DownView()
        view.down = action
        view.identifier = NSUserInterfaceItemIdentifier("cover")
        return view
    }
    func updateNSView(_ nsView: DownView, context: Context) {}
}

enum Kind: String, CaseIterable { case button, plain, down }
enum Clip: String, CaseIterable { case none, clipped, circle, corner40, mask50, hstack }
enum Below: String, CaseIterable { case nothing, swiftUI, nsButton, scroll }

@MainActor func platformView(_ kind: Kind, _ seen: Seen) -> AnyView {
    switch kind {
    case .button: return AnyView(PushButton(name: "cover", action: { seen.cover += 1 }))
    case .plain: return AnyView(Plain())
    case .down: return AnyView(Down(action: { seen.cover += 1 }))
    }
}

// The platform view is 200x200 in the middle of a 300x240 window; the clip leaves its middle.
@MainActor func cut(_ clip: Clip, _ view: AnyView) -> AnyView {
    let big = view.frame(width: 200, height: 200)
    switch clip {
    case .none: return AnyView(big)
    case .clipped, .hstack: return AnyView(big.frame(width: 100, height: 100).clipped())
    case .circle: return AnyView(big.frame(width: 100, height: 100).clipShape(Circle()))
    case .corner40: return AnyView(big.frame(width: 100, height: 100).cornerRadius(40))
    case .mask50: return AnyView(big.mask(Rectangle().frame(width: 50, height: 50)))
    }
}

struct Root: View {
    let kind: Kind
    let clip: Clip
    let below: Below
    let seen: Seen

    // 60 points wide, x 40..100, under the cut-off part on the left.
    @ViewBuilder var neighbour: some View {
        switch below {
        case .nothing, .scroll:
            Color.clear.frame(width: 60, height: 100)
        case .swiftUI:
            Button(action: { seen.swiftUI += 1 }) { Color.blue.frame(width: 60, height: 100) }.buttonStyle(.plain)
        case .nsButton:
            PushButton(action: { seen.nsButton += 1 }).frame(width: 60, height: 100)
        }
    }

    var body: some View {
        ZStack {
            if below == .scroll {
                ScrollView { Color.blue.frame(width: 300, height: 1000) }.frame(width: 300, height: 240)
                cut(clip, platformView(kind, seen))
            } else if clip == .hstack {
                // Siblings in a stack: the neighbour ends where the clip begins.
                HStack(spacing: 0) {
                    neighbour
                    cut(clip, platformView(kind, seen))
                    Color.clear.frame(width: 60, height: 100)
                }
            } else {
                HStack(spacing: 100) {
                    neighbour
                    Color.clear.frame(width: 60, height: 100)
                }
                cut(clip, platformView(kind, seen))
            }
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

@MainActor func all<V: NSView>(_ type: V.Type, _ view: NSView) -> [V] {
    ((view as? V).map { [$0] } ?? []) + view.subviews.flatMap { all(type, $0) }
}

var eventNumber = 0

@MainActor func click(_ window: NSWindow, _ point: NSPoint) {
    eventNumber += 1
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        let event = NSEvent.mouseEvent(
            with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber, clickCount: 1,
            pressure: type == .leftMouseDown ? 1 : 0)!
        NSApp.postEvent(event, atStart: false)
    }
    pump(0.3)
}

@MainActor func wheel(_ window: NSWindow, _ point: NSPoint) {
    let screen = window.convertPoint(toScreen: point)
    let event = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: -40, wheel2: 0, wheel3: 0)!
    event.location = CGPoint(x: screen.x, y: NSScreen.screens[0].frame.height - screen.y)
    CGWarpMouseCursorPosition(event.location)
    pump(0.1)
    event.post(tap: .cghidEventTap)
    pump(0.3)
}

// The platform view and its containers up to the hosting view: which of them clip, and how.
@MainActor func chain(_ view: NSView) -> String {
    var parts: [String] = []
    var current: NSView? = view
    while let v = current, !String(describing: type(of: v)).hasPrefix("NSHostingView") {
        let layer = v.layer
        let name = String(String(describing: type(of: v)).prefix { $0 != "<" })
        parts.append("\(name)[\(Int(v.frame.width))x\(Int(v.frame.height))"
            + (v.clipsToBounds ? " clipsToBounds" : "")
            + (layer?.masksToBounds == true ? " masksToBounds" : "")
            + (layer?.mask != nil ? " layerMask" : "")
            + ((layer?.cornerRadius ?? 0) > 0 ? " radius\(Int(layer!.cornerRadius))" : "") + "]")
        current = v.superview
    }
    return parts.joined(separator: "<")
}

@MainActor func withWindow(_ root: Root, _ body: (NSWindow) -> Void) {
    let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 300, height: 240), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: root)
    window.setContentSize(NSSize(width: 300, height: 240))
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    window.contentView!.layoutSubtreeIfNeeded()
    pump(0.3)
    body(window)
    window.orderOut(nil)
    window.close()
    pump(0.05)
}

// Window coordinates. The clip is x 100..200, y 70..170; the platform view is x 50..250, y 20..220.
let points: [(String, NSPoint)] = [
    ("visible", NSPoint(x: 150, y: 120)),
    // Cut off, nothing under it in any case.
    ("cutEmpty", NSPoint(x: 150, y: 200)),
    // Cut off, over the neighbour.
    ("cutNeighbour", NSPoint(x: 75, y: 120)),
    // Inside the clip's square, outside the circle and the round corner.
    ("corner", NSPoint(x: 106, y: 76)),
    // Inside the 100x100 frame, outside a mask of 50x50.
    ("outsideMask", NSPoint(x: 115, y: 120)),
    // Outside the platform view too: the control.
    ("outsideView", NSPoint(x: 280, y: 228)),
]

@MainActor func run() {
    setvbuf(stdout, nil, _IOLBF, 0)
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()
    pump(1)
    print("trusted-for-posting=\(CGPreflightPostEventAccess())")
    for kind in Kind.allCases {
        for clip in Clip.allCases {
            for below in Below.allCases {
                if clip == .hstack && (below == .nothing || below == .scroll) { continue }
                let seen = Seen()
                var line = "case=\(kind.rawValue) clip=\(clip.rawValue) below=\(below.rawValue)"
                withWindow(Root(kind: kind, clip: clip, below: below, seen: seen)) { window in
                    let content = window.contentView!
                    let covers = all(NSView.self, content).filter { $0.identifier?.rawValue == "cover" }
                    guard let cover = covers.first else { line += " noCoverFound"; return }
                    if below == .nothing { print("chain kind=\(kind.rawValue) clip=\(clip.rawValue): \(chain(cover))") }
                    let scroll = all(NSScrollView.self, content).first
                    for (name, point) in points {
                        let hit = content.superview!.hitTest(point)
                        let answer: String
                        if let hit {
                            if hit.isDescendant(of: cover) { answer = "cover" }
                            else if hit === content { answer = "host" }
                            else if let scroll, hit.isDescendant(of: scroll) { answer = "scroll" }
                            else if hit is NSButton { answer = "neighbourButton" }
                            else { answer = "other" }
                        } else { answer = "nil" }
                        line += " \(name):hit=\(answer)"
                        seen.cover = 0; seen.swiftUI = 0; seen.nsButton = 0
                        click(window, point)
                        var who: [String] = []
                        if seen.cover > 0 { who.append("cover") }
                        if seen.swiftUI > 0 { who.append("swiftUI") }
                        if seen.nsButton > 0 { who.append("nsButton") }
                        line += ",click=\(who.isEmpty ? "-" : who.joined(separator: "+"))"
                        if below == .scroll {
                            if let scroll {
                                let before = scroll.contentView.bounds.origin.y
                                wheel(window, point)
                                line += ",wheel=\(abs(scroll.contentView.bounds.origin.y - before) > 0.5 ? "yes" : "no")"
                            }
                        }
                    }
                }
                print(line)
            }
        }
    }
    print("done")
}

MainActor.assumeIsolated { run() }
