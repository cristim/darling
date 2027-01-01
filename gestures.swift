// Which gestures around an AppKit view fire, and what the view gets. Public API, our own views; the same source runs on a
// Mac and in Darling. One line per input: "risk=gesture ... input=... | answers # numbers"; the numbers are not judged.
// Inputs: click, again and last (clicks), double, hold (0.9 s), drag (30 points). Answers:
//   before, after  the gesture's action ran before or after the release of the button (drag gesture: onChanged, onEnded)
//   down, drag, up what the view itself was told; a control: whether its action ran (down only)
// usage: gestures INNER   one of Inner; a process each, so that one that hangs (ends after 2 minutes, rc 3) costs only itself
import AppKit
import SwiftUI

func yn(_ value: Bool) -> String { value ? "yes" : "no" }

@MainActor func pump(_ seconds: TimeInterval) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        let until = Date(timeIntervalSinceNow: 0.02)
        #if DARLING // cocotron's header lacks the Swift name
        let event = NSApp.nextEvent(matchingMask: -1, until: until, inMode: .default, dequeue: true)
        #else
        let event = NSApp.nextEvent(matching: .any, until: until, inMode: .default, dequeue: true)
        #endif
        if let event { NSApp.sendEvent(event) }
    }
}

final class Seen {
    var released = false
    var before = 0, after = 0
    var down = 0, drag = 0, up = 0
    func fired() { if released { after += 1 } else { before += 1 } }
    func clear() { released = false; before = 0; after = 0; down = 0; drag = 0; up = 0 }
}

enum Inner: String, CaseIterable { case none, plain, handles, passes, drags, loop, button, slider }
enum Around: String, CaseIterable { case tap, double, long, drag }

/// Takes the press and tells nobody else, or passes everything on.
final class HandlingView: NSView {
    var seen: Seen!
    var passes = false
    override func mouseDown(with event: NSEvent) { seen.down += 1; if passes { super.mouseDown(with: event) } }
    override func mouseDragged(with event: NSEvent) { seen.drag += 1; if passes { super.mouseDragged(with: event) } }
    override func mouseUp(with event: NSEvent) { seen.up += 1; if passes { super.mouseUp(with: event) } }
}

/// Handles only drags.
final class DragsView: NSView {
    var seen: Seen!
    override func mouseDragged(with event: NSEvent) { seen.drag += 1 }
}

/// Takes the events up to the release from the queue itself.
final class LoopView: NSView {
    var seen: Seen!
    override func mouseDown(with event: NSEvent) {
        seen.down += 1
        while true {
            #if DARLING
            let mask = 1 << Int(NSEvent.EventType.leftMouseUp.rawValue) | 1 << Int(NSEvent.EventType.leftMouseDragged.rawValue)
            let next = window?.nextEvent(matchingMask: mask, until: .distantFuture, inMode: .eventTracking, dequeue: true)
            #else
            let next = window?.nextEvent(matching: [.leftMouseUp, .leftMouseDragged], until: .distantFuture, inMode: .eventTracking,
                                         dequeue: true)
            #endif
            guard let next else { return }
            if next.type == .leftMouseUp { seen.up += 1; return }
            seen.drag += 1
        }
    }
}

final class Target: NSObject {
    let seen: Seen
    init(_ seen: Seen) { self.seen = seen }
    @objc func act(_ sender: Any?) { seen.down += 1 }
}

struct InnerView: NSViewRepresentable {
    let inner: Inner
    let seen: Seen
    func makeCoordinator() -> Target { Target(seen) }
    func makeNSView(context: Context) -> NSView {
        switch inner {
        case .none, .plain: return NSView(frame: .zero)
        case .handles, .passes:
            let view = HandlingView(frame: .zero)
            view.seen = seen
            view.passes = inner == .passes
            return view
        case .drags:
            let view = DragsView(frame: .zero)
            view.seen = seen
            return view
        case .loop:
            let view = LoopView(frame: .zero)
            view.seen = seen
            return view
        case .button: return NSButton(title: "ours", target: context.coordinator, action: #selector(Target.act(_:)))
        case .slider:
            let slider = NSSlider(frame: .zero)
            slider.minValue = 0
            slider.maxValue = 1
            slider.target = context.coordinator
            slider.action = #selector(Target.act(_:))
            return slider
        }
    }
    func updateNSView(_ view: NSView, context: Context) {}
}

struct AroundModifier: ViewModifier {
    let around: Around
    let seen: Seen
    @ViewBuilder func body(content: Content) -> some View {
        switch around {
        case .tap: content.onTapGesture { seen.fired() }
        case .double: content.onTapGesture(count: 2) { seen.fired() }
        case .long: content.onLongPressGesture { seen.fired() }
        case .drag: content.gesture(DragGesture(minimumDistance: 0).onChanged { _ in seen.before += 1 }.onEnded { _ in seen.after += 1 })
        }
    }
}

// A card of 200 by 200 in a window of 300 by 300; the AppKit view, 100 by 40, is in the card's middle.
struct Root: View {
    let inner: Inner
    let around: Around
    let onParent: Bool
    let seen: Seen

    private var card: some View {
        ZStack {
            Color.yellow
            if inner != .none { InnerView(inner: inner, seen: seen).frame(width: 100, height: 40) }
        }
        .frame(width: 200, height: 200)
    }

    var body: some View {
        if onParent {
            VStack { card }.frame(width: 300, height: 300).contentShape(Rectangle()).modifier(AroundModifier(around: around, seen: seen))
        } else {
            card.modifier(AroundModifier(around: around, seen: seen)).frame(width: 300, height: 300)
        }
    }
}

var eventNumber = 0

/// Posts events at their times, also while a view runs its own loop, and waits until `rest` after the last.
@MainActor func play(_ window: NSWindow, _ seen: Seen, _ steps: [(at: TimeInterval, type: NSEvent.EventType, x: CGFloat, count: Int)]) {
    for (at, type, x, count) in steps {
        let timer = Timer(timeInterval: at, repeats: false) { _ in
            if type == .leftMouseDown { eventNumber += 1 }
            if type == .leftMouseUp, at == steps.last!.at { seen.released = true }
            let event = NSEvent.mouseEvent(
                with: type, location: NSPoint(x: x, y: 150), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber, clickCount: count,
                pressure: type == .leftMouseUp ? 0 : 1)!
            NSApp.postEvent(event, atStart: false)
        }
        RunLoop.main.add(timer, forMode: .common)
    }
    pump(steps.last!.at + 0.9)
}

typealias Step = (at: TimeInterval, type: NSEvent.EventType, x: CGFloat, count: Int)
let click: [Step] = [(0, .leftMouseDown, 150, 1), (0.05, .leftMouseUp, 150, 1)]
let doubleClick: [Step] = click + [(0.12, .leftMouseDown, 150, 2), (0.17, .leftMouseUp, 150, 2)]
let hold: [Step] = [(0, .leftMouseDown, 150, 1), (0.9, .leftMouseUp, 150, 1)]
let drag: [Step] = [(0, .leftMouseDown, 150, 1), (0.05, .leftMouseDragged, 160, 1), (0.1, .leftMouseDragged, 170, 1),
                    (0.15, .leftMouseDragged, 180, 1), (0.2, .leftMouseUp, 180, 1)]

@MainActor func run(_ inner: Inner) {
    for around in Around.allCases {
        for onParent in [false, true] {
            let seen = Seen()
            let size = NSSize(width: 300, height: 300)
            let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 200, y: 200), size: size), styleMask: [.titled],
                                  backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: Root(inner: inner, around: around, onParent: onParent, seen: seen))
            window.setContentSize(size)
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            pump(0.5)
            let inputs: [(String, [Step])]
            switch around {
            case .tap: inputs = [("click", click), ("again", click), ("hold", hold), ("drag", drag), ("last", click)]
            case .double: inputs = [("click", click), ("double", doubleClick)]
            case .long: inputs = [("click", click), ("hold", hold), ("last", click)]
            case .drag: inputs = [("click", click), ("drag", drag), ("last", click)]
            }
            for (name, steps) in inputs {
                seen.clear()
                play(window, seen, steps)
                print("risk=gesture inner=\(inner.rawValue) around=\(around.rawValue) on=\(onParent ? "parent" : "card") input=\(name)"
                    + " | before=\(yn(seen.before > 0)) after=\(yn(seen.after > 0)) down=\(yn(seen.down > 0)) drag=\(yn(seen.drag > 0))"
                    + " up=\(yn(seen.up > 0)) # before=\(seen.before) after=\(seen.after) down=\(seen.down) drag=\(seen.drag) up=\(seen.up)"
                    + " key=\(yn(window.isKeyWindow))")
            }
            window.orderOut(nil)
            window.close()
            pump(0.1)
        }
    }
}

@main
struct Gestures {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IOLBF, 0)
        guard let inner = CommandLine.arguments.dropFirst().first.flatMap(Inner.init(rawValue:)) else {
            print("usage: gestures \(Inner.allCases.map(\.rawValue).joined(separator: "|"))")
            exit(2)
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + 120) {
            print("no end after 2 minutes: \(inner.rawValue)")
            exit(3)
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        pump(1)
        run(inner)
        exit(0)
    }
}
