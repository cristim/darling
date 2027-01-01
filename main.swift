// Which transparent views above a SwiftUI ScrollView take a click and the wheel. Public API, our own views and text.
import AppKit
import SwiftUI

final class Counts { var button = 0; var card = 0; var cover = 0 }

struct Plain: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { NSView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

// The last nested hosting view that was made, to ask it on its own.
var nested: NSView?

struct Nested<Content: View>: NSViewRepresentable {
    let content: Content
    func makeNSView(context: Context) -> NSHostingView<Content> {
        let view = NSHostingView(rootView: content)
        nested = view
        return view
    }
    func updateNSView(_ nsView: NSHostingView<Content>, context: Context) {}
}

// A wrapper whose view answers no hit test, alone and with a plain view inside.
final class NoHitView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

struct NoHit: NSViewRepresentable {
    let child: Bool
    func makeNSView(context: Context) -> NoHitView {
        let view = NoHitView(frame: NSRect(x: 0, y: 0, width: 300, height: 240))
        if child {
            let inner = NSView(frame: view.bounds)
            inner.autoresizingMask = [.width, .height]
            view.addSubview(inner)
        }
        return view
    }
    func updateNSView(_ nsView: NoHitView, context: Context) {}
}

enum Cover: String, CaseIterable {
    case none, opaqueWhite, clear, clearShape, white0001, red0, stack0, stack001, composited0, colorNoHit
    case groupNoHitChildYes, rectClear, hidden, plain, plainNoHit, plain0, plainHidden
    case nestedClear, nestedEmpty, nestedText, canvasEmpty, gradientClear
    case view005, view01, view02, view05, view1, view1in1, view1in1group, fill001, fill0005, fill0, plain01, plain1, nilHit, nilHitChild
    case viewP10, viewP15, viewP20, viewP30, viewP50, viewP70, viewP90, viewP100, groupG10, groupG15, groupG20, groupG30, groupG50, groupG70, groupG90, groupG100
}

struct Tap: ViewModifier {
    let on: Bool
    let counts: Counts
    func body(content: Content) -> some View {
        if on { content.onTapGesture { counts.cover += 1 } } else { content }
    }
}

@MainActor func cover(_ kind: Cover, _ tap: Tap) -> AnyView {
    let stack = VStack(spacing: 0) {
        Text("our cover")
        Color.green
    }
    switch kind {
    case .view005: return AnyView(stack.modifier(tap).opacity(0.005))
    case .view01: return AnyView(stack.modifier(tap).opacity(0.01))
    case .view02: return AnyView(stack.modifier(tap).opacity(0.02))
    case .view05: return AnyView(stack.modifier(tap).opacity(0.05))
    case .view1: return AnyView(stack.modifier(tap).opacity(0.1))
    case .view1in1: return AnyView(ZStack { stack.modifier(tap).opacity(0.1) }.opacity(0.1))
    case .view1in1group:
        return AnyView(ZStack { stack.modifier(tap).opacity(0.1) }.compositingGroup().opacity(0.1))
    case .fill001: return AnyView(Color.red.opacity(0.001).modifier(tap))
    case .fill0005: return AnyView(Color.red.opacity(0.0005).modifier(tap))
    case .fill0: return AnyView(Color.red.opacity(0).modifier(tap))
    case .plain01: return AnyView(Plain().modifier(tap).opacity(0.01))
    case .plain1: return AnyView(Plain().modifier(tap).opacity(0.1))
    case .nilHit: return AnyView(NoHit(child: false).modifier(tap))
    case .nilHitChild: return AnyView(NoHit(child: true).modifier(tap))
    case .none: return AnyView(EmptyView())
    case .viewP10: return AnyView(Plain().modifier(tap).opacity(0.1))
    case .groupG10: return AnyView(stack.modifier(tap).opacity(0.1))
    case .viewP15: return AnyView(Plain().modifier(tap).opacity(0.15))
    case .groupG15: return AnyView(stack.modifier(tap).opacity(0.15))
    case .viewP20: return AnyView(Plain().modifier(tap).opacity(0.2))
    case .groupG20: return AnyView(stack.modifier(tap).opacity(0.2))
    case .viewP30: return AnyView(Plain().modifier(tap).opacity(0.3))
    case .groupG30: return AnyView(stack.modifier(tap).opacity(0.3))
    case .viewP50: return AnyView(Plain().modifier(tap).opacity(0.5))
    case .groupG50: return AnyView(stack.modifier(tap).opacity(0.5))
    case .viewP70: return AnyView(Plain().modifier(tap).opacity(0.7))
    case .groupG70: return AnyView(stack.modifier(tap).opacity(0.7))
    case .viewP90: return AnyView(Plain().modifier(tap).opacity(0.9))
    case .groupG90: return AnyView(stack.modifier(tap).opacity(0.9))
    case .viewP100: return AnyView(Plain().modifier(tap).opacity(1))
    case .groupG100: return AnyView(stack.modifier(tap).opacity(1))
    case .opaqueWhite: return AnyView(Color.white.modifier(tap))
    case .clear: return AnyView(Color.clear.modifier(tap))
    case .clearShape: return AnyView(Color.clear.contentShape(Rectangle()).modifier(tap))
    case .white0001: return AnyView(Color.white.opacity(0.001).modifier(tap))
    case .red0: return AnyView(Color.red.opacity(0).modifier(tap))
    case .stack0: return AnyView(stack.modifier(tap).opacity(0))
    case .stack001: return AnyView(stack.modifier(tap).opacity(0.01))
    case .composited0: return AnyView(stack.modifier(tap).compositingGroup().opacity(0))
    case .colorNoHit: return AnyView(Color.red.modifier(tap).allowsHitTesting(false))
    case .groupNoHitChildYes:
        return AnyView(ZStack { Color.green.modifier(tap).allowsHitTesting(true) }.allowsHitTesting(false))
    case .rectClear: return AnyView(Rectangle().fill(Color.clear).modifier(tap))
    case .hidden: return AnyView(Color.red.modifier(tap).hidden())
    case .plain: return AnyView(Plain().modifier(tap))
    case .plainNoHit: return AnyView(Plain().modifier(tap).allowsHitTesting(false))
    case .plain0: return AnyView(Plain().modifier(tap).opacity(0))
    case .plainHidden: return AnyView(Plain().modifier(tap).hidden())
    case .nestedClear: return AnyView(Nested(content: Color.clear).modifier(tap))
    case .nestedEmpty: return AnyView(Nested(content: EmptyView()).modifier(tap))
    case .nestedText:
        let text = Text("our cover").frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        return AnyView(Nested(content: text).modifier(tap))
    case .canvasEmpty: return AnyView(Canvas { _, _ in }.modifier(tap))
    case .gradientClear:
        let gradient = LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom)
        return AnyView(gradient.modifier(tap))
    }
}

// From the top: a button 0..60, a card 60..200, then filler. The window is 300 by 240.
struct Root: View {
    let kind: Cover
    let overlay: Bool
    let tap: Bool
    let counts: Counts

    var scroll: some View {
        ScrollView {
            VStack(spacing: 0) {
                Button(action: { counts.button += 1 }) {
                    Color.orange.frame(width: 300, height: 60).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(Color.blue).frame(width: 300, height: 140)
                    .onTapGesture { counts.card += 1 }
                Color.gray.frame(width: 300, height: 1000)
            }
        }
        .frame(width: 300, height: 240)
    }

    var body: some View {
        let over = cover(kind, Tap(on: tap, counts: counts))
        if overlay {
            scroll.overlay { over }
        } else {
            ZStack {
                scroll
                over
            }
            .frame(width: 300, height: 240)
        }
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
    if let scroll = view as? NSScrollView { return scroll }
    for subview in view.subviews {
        if let found = findScrollView(subview) { return found }
    }
    return nil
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
    pump(0.6)
}

@MainActor func wheelEvent(_ window: NSWindow, _ point: NSPoint) -> CGEvent {
    let screen = window.convertPoint(toScreen: point)
    let event = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: -40, wheel2: 0, wheel3: 0)!
    event.location = CGPoint(x: screen.x, y: NSScreen.screens[0].frame.height - screen.y)
    event.setIntegerValueField(.mouseEventWindowUnderMousePointer, value: Int64(window.windowNumber))
    event.setIntegerValueField(.mouseEventWindowUnderMousePointerThatCanHandleThisEvent, value: Int64(window.windowNumber))
    return event
}

@MainActor func yn(_ value: Bool) -> String { value ? "yes" : "no" }

// `send`: the event goes to NSApp.sendEvent. `post`: it goes into the system event stream under the pointer.
enum Wheel { case send, post }

@MainActor func withCase(_ kind: Cover, overlay: Bool, tap: Bool, _ body: (NSWindow, NSScrollView, Counts) -> Void) {
    let counts = Counts()
    let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 300, height: 240), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: Root(kind: kind, overlay: overlay, tap: tap, counts: counts))
    window.setContentSize(NSSize(width: 300, height: 240))
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    window.contentView!.layoutSubtreeIfNeeded()
    pump(0.6)
    if let scroll = findScrollView(window.contentView!) {
        body(window, scroll, counts)
    } else {
        print("case=\(kind.rawValue) NO SCROLL VIEW")
    }
    window.orderOut(nil)
    window.close()
    pump(0.1)
}

@MainActor func scrolled(_ kind: Cover, overlay: Bool, tap: Bool, _ how: Wheel) -> String {
    var answer = "?"
    withCase(kind, overlay: overlay, tap: tap) { window, scroll, _ in
        let point = NSPoint(x: 150, y: 120)
        let before = scroll.contentView.bounds.origin.y
        let event = wheelEvent(window, point)
        var note = ""
        switch how {
        case .send:
            let nsEvent = NSEvent(cgEvent: event)!
            if nsEvent.window !== window || abs(nsEvent.locationInWindow.x - point.x) > 1 || abs(nsEvent.locationInWindow.y - point.y) > 1 {
                note = "(event window \(nsEvent.window === window ? "ours" : "not ours") at \(nsEvent.locationInWindow))"
            }
            NSApp.sendEvent(nsEvent)
        case .post:
            CGWarpMouseCursorPosition(event.location)
            pump(0.1)
            event.post(tap: .cghidEventTap)
        }
        pump(0.6)
        answer = yn(abs(scroll.contentView.bounds.origin.y - before) > 0.5) + note
    }
    return answer
}

@MainActor func run() {
setvbuf(stdout, nil, _IOLBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.finishLaunching()
pump(1)
print("trusted-for-posting=\(CGPreflightPostEventAccess())")

let added: [Cover] = [.none, .viewP10, .viewP15, .viewP20, .viewP30, .viewP50, .viewP70, .viewP90, .viewP100, .groupG10, .groupG15, .groupG20, .groupG30, .groupG50, .groupG70, .groupG90, .groupG100]
var cases: [(Cover, Bool, Bool)] = []
for kind in added {
    for overlay in [false, true] {
        for tap in [false, true] where !(tap && kind == .none) {
            cases.append((kind, overlay, tap))
        }
    }
}
for (kind, overlay, tap) in cases {
            var line = "case=\(kind.rawValue) in=\(overlay ? "overlay" : "zstack") covertap=\(tap ? 1 : 0)"
            nested = nil
            withCase(kind, overlay: overlay, tap: tap) { window, scroll, counts in
                let card = NSPoint(x: 150, y: 120)
                if let nested, let parent = nested.superview {
                    let alone = nested.hitTest(parent.convert(card, from: nil))
                    line += " nestedAlone=\(alone == nil ? "nil" : alone === nested ? "itself" : "descendant")"
                }
                let hit = window.contentView!.superview!.hitTest(card)
                line += " hitInScroll=\(yn(hit?.isDescendant(of: scroll) ?? false))"
                line += " key=\(yn(window.isKeyWindow))"
                click(window, NSPoint(x: 150, y: 210))
                line += " button=\(yn(counts.button > 0))"
                line += " coverAtButton=\(tap ? yn(counts.cover > 0) : "-")"
                counts.cover = 0
                click(window, card)
                line += " card=\(yn(counts.card > 0))"
                line += " coverAtCard=\(tap ? yn(counts.cover > 0) : "-")"
            }
            line += " wheelPost=\(scrolled(kind, overlay: overlay, tap: tap, .post))"
            print(line)
}
print("done")
}

MainActor.assumeIsolated { run() }
