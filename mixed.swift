// What ends a mouse gesture halfway: the right button during a left press, and Command let go or pressed in the middle. Public
// API, our own views; the same source runs on a Mac and in Darling. Two lines per case, both judged up to "#":
//   risk=mixed shape=... input=... | fired=... state=...        the case itself, in a new window
//   risk=mixed shape=... input=...-next | fired=... state=...   then, in the same window, a good gesture (is anything stuck?)
// fired: our closures in order, "changed" in a row once. state: the GestureState when all is over (on, off; - without one).
// Shapes: tap, long, drag      left button, no keys
//   ctap, cdrag, cdouble       need Command; -in: closures inside .modifiers(.command), -out: after it
//   ...-or-p                   the same, exclusively before a plain tap; its next gesture is a plain click
//   cdrag-..-or-d              the same, exclusively before a plain drag (ch-plain, plain-ended)
//   clong                      a long press that needs Command, closures in or out
//   lseq, tseq                 a long press, or a tap, sequenced before a drag that needs Command; the drag's own closures
//                              (ch-drag, drag-ended) in or out of .modifiers, and those of the sequence: ch-first, ch-second
//                              (no drag yet), ch-both, and seq-ended (-nil: without a drag value)
// Events carry their flags; a flagsChanged event is sent where the key changes. Numbers: counts of what the queue delivered.
// usage: mixed list | mixed more | mixed SHAPE...   more: the names of the shapes after cdouble
import AppKit
import SwiftUI

func yn(_ value: Bool) -> String { value ? "yes" : "no" }

final class Seen {
    var fired: [String] = []
    var state = "-"
    var down = 0, drag = 0, up = 0, rightDown = 0, rightUp = 0, keys = 0
    func fire(_ name: String) { if !name.hasPrefix("ch") || fired.last != name { fired.append(name) } }
    func clear() { fired = []; down = 0; drag = 0; up = 0; rightDown = 0; rightUp = 0; keys = 0 }
    func count(_ type: NSEvent.EventType) {
        switch type {
        case .leftMouseDown: down += 1
        case .leftMouseDragged: drag += 1
        case .leftMouseUp: up += 1
        case .rightMouseDown: rightDown += 1
        case .rightMouseUp: rightUp += 1
        case .flagsChanged: keys += 1
        default: break
        }
    }
}

@MainActor func pump(_ seconds: TimeInterval, _ seen: Seen? = nil) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        let until = Date(timeIntervalSinceNow: 0.01)
        #if DARLING // cocotron's header lacks the Swift name
        let event = NSApp.nextEvent(matchingMask: -1, until: until, inMode: .default, dequeue: true)
        #else
        let event = NSApp.nextEvent(matching: .any, until: until, inMode: .default, dequeue: true)
        #endif
        if let event {
            seen?.count(event.type)
            NSApp.sendEvent(event)
        }
    }
}

extension View {
    @ViewBuilder func attach<G: Gesture>(_ gesture: G, orPlain: Bool, _ seen: Seen) -> some View {
        if orPlain {
            self.gesture(gesture.exclusively(before: TapGesture().onEnded { seen.fire("plain") }))
        } else {
            self.gesture(gesture)
        }
    }
}

struct Card: View {
    let shape: String
    let seen: Seen
    @GestureState private var isOn = false

    private var drag: DragGesture { DragGesture(minimumDistance: 0) }

    private var plainDrag: some Gesture { drag.onChanged { _ in seen.fire("ch-plain") }.onEnded { _ in seen.fire("plain-ended") } }
    private func commandDrag(inside: Bool) -> AnyGesture<DragGesture.Value> {
        inside ? AnyGesture(drag.updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
            .onEnded { _ in seen.fire("ended") }.modifiers(.command))
            : AnyGesture(drag.modifiers(.command).updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("ended") })
    }
    private var innerDrag: some Gesture<DragGesture.Value> {
        drag.onChanged { _ in seen.fire("ch-drag") }.onEnded { _ in seen.fire("drag-ended") }
    }
    private var outerDrag: some Gesture<DragGesture.Value> {
        drag.modifiers(.command).onChanged { _ in seen.fire("ch-drag") }.onEnded { _ in seen.fire("drag-ended") }
    }
    private func sequence<A: Gesture, B: Gesture>(_ a: A, _ b: B) -> some Gesture where A.Value == Bool, B.Value == DragGesture.Value {
        a.sequenced(before: b).updating($isOn) { _, on, _ in on = true }.onChanged { value in
            switch value {
            case .first: seen.fire("ch-first")
            case .second(_, nil): seen.fire("ch-second")
            case .second: seen.fire("ch-both")
            }
        }.onEnded { value in
            if case .second(_, .some) = value { seen.fire("seq-ended") } else { seen.fire("seq-ended-nil") }
        }
    }

    @ViewBuilder private var card: some View {
        let base = Color.yellow
        let orPlain = shape.hasSuffix("-or-p")
        switch shape.replacingOccurrences(of: "-or-p", with: "") {
        case "tap": base.gesture(TapGesture().onEnded { seen.fire("tap") })
        case "long": base.gesture(LongPressGesture().updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("long") })
        case "drag": base.gesture(drag.updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("ended") })
        case "ctap-in": base.attach(TapGesture().onEnded { seen.fire("command") }.modifiers(.command), orPlain: orPlain, seen)
        case "ctap-out": base.attach(TapGesture().modifiers(.command).onEnded { seen.fire("command") }, orPlain: orPlain, seen)
        case "cdouble-in": base.attach(TapGesture(count: 2).onEnded { seen.fire("double") }.modifiers(.command), orPlain: orPlain, seen)
        case "cdouble-out": base.attach(TapGesture(count: 2).modifiers(.command).onEnded { seen.fire("double") }, orPlain: orPlain, seen)
        case "cdrag-in": base.attach(drag.updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("ended") }.modifiers(.command), orPlain: orPlain, seen)
        case "cdrag-in-or-d": base.gesture(commandDrag(inside: true).exclusively(before: plainDrag))
        case "cdrag-out-or-d": base.gesture(commandDrag(inside: false).exclusively(before: plainDrag))
        case "clong-in": base.gesture(LongPressGesture().updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("long") }.modifiers(.command))
        case "clong-out": base.gesture(LongPressGesture().modifiers(.command).updating($isOn) { _, on, _ in on = true }
                .onChanged { _ in seen.fire("changed") }.onEnded { _ in seen.fire("long") })
        case "lseq-in": base.gesture(sequence(LongPressGesture(), innerDrag.modifiers(.command)))
        case "lseq-out": base.gesture(sequence(LongPressGesture(), outerDrag))
        case "tseq-in": base.gesture(sequence(TapGesture().map { _ in true }, innerDrag.modifiers(.command)))
        case "tseq-out": base.gesture(sequence(TapGesture().map { _ in true }, outerDrag))
        default: base.attach(drag.modifiers(.command).updating($isOn) { _, on, _ in on = true }.onChanged { _ in seen.fire("changed") }
                .onEnded { _ in seen.fire("ended") }, orPlain: orPlain, seen)
        }
    }

    var body: some View {
        if shape.contains("drag") || shape.contains("long") || shape.contains("seq") { seen.state = isOn ? "on" : "off" }
        return card.frame(width: 300, height: 300)
    }
}

enum Step {
    case down, move(CGFloat), up, rightDown, rightUp, key(Bool)
}
typealias Steps = [(at: TimeInterval, step: Step)]

var eventNumber = 0
var command = false
var clicks = 1

@MainActor func post(_ step: Step, _ window: NSWindow) {
    func mouse(_ type: NSEvent.EventType, _ x: CGFloat, _ count: Int) -> NSEvent? {
        NSEvent.mouseEvent(
            with: type, location: NSPoint(x: x, y: 150), modifierFlags: command ? .command : [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber,
            clickCount: count, pressure: type == .leftMouseUp || type == .rightMouseUp ? 0 : 1)
    }
    let event: NSEvent?
    switch step {
    case .down:
        eventNumber += 1
        event = mouse(.leftMouseDown, 150, clicks)
    case let .move(x): event = mouse(.leftMouseDragged, x, clicks)
    case .up: event = mouse(.leftMouseUp, lastX, clicks)
    case .rightDown: event = mouse(.rightMouseDown, 150, 1)
    case .rightUp: event = mouse(.rightMouseUp, 150, 1)
    case let .key(isDown):
        command = isDown
        event = NSEvent.keyEvent(
            with: .flagsChanged, location: .zero, modifierFlags: command ? .command : [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: 55)
    }
    if case let .move(x) = step { lastX = x }
    if case .down = step { lastX = 150 }
    guard let event else { print("no event for \(step)"); exit(4) }
    NSApp.postEvent(event, atStart: false)
}
var lastX: CGFloat = 150

/// A second .down within 0.3 s of the last release counts as a double click.
@MainActor func play(_ window: NSWindow, _ seen: Seen, _ steps: Steps) {
    var lastUp = -1.0
    for (at, step) in steps {
        var count: Int?
        if case .down = step { count = lastUp >= 0 && at - lastUp < 0.3 ? 2 : 1 }
        if case .up = step { lastUp = at }
        let timer = Timer(timeInterval: 0.01 + at, repeats: false) { _ in
            MainActor.assumeIsolated {
                if let count { clicks = count }
                post(step, window)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
    }
    pump(steps.last!.at + 1.1, seen)
}

let click: Steps = [(0, .down), (0.1, .up)]
let move: Steps = [(0, .down), (0.1, .move(160)), (0.2, .move(170)), (0.3, .move(180)), (0.4, .up)]
func withCommand(_ steps: Steps) -> Steps {
    [(0, .key(true))] + steps.map { ($0.at + 0.05, $0.step) } + [(steps.last!.at + 0.15, .key(false))]
}

func inputs(_ shape: String) -> (cases: [(String, Steps)], next: Steps) {
    switch shape {
    case "tap":
        return ([("alone", [(0, .down), (0.4, .up)]),
                 ("right-inside", [(0, .down), (0.1, .rightDown), (0.2, .rightUp), (0.4, .up)]),
                 ("right-overlaps", [(0, .down), (0.1, .rightDown), (0.3, .up), (0.4, .rightUp)])], click)
    case "long":
        return ([("alone", [(0, .down), (0.9, .up)]),
                 ("right-inside", [(0, .down), (0.1, .rightDown), (0.2, .rightUp), (0.9, .up)]),
                 ("right-overlaps", [(0, .down), (0.1, .rightDown), (0.9, .up), (1.0, .rightUp)])], [(0, .down), (0.9, .up)])
    case "drag":
        return ([("alone", move),
                 ("right-inside", [(0, .down), (0.1, .move(160)), (0.15, .rightDown), (0.25, .rightUp), (0.3, .move(170)), (0.4, .move(180)), (0.5, .up)]),
                 ("right-overlaps", [(0, .down), (0.1, .move(160)), (0.15, .rightDown), (0.3, .move(170)), (0.4, .up), (0.5, .rightUp)])], move)
    default: break
    }
    if shape.hasPrefix("clong") {
        let good = withCommand([(0, .down), (0.85, .up)])
        func press(_ middle: Steps) -> Steps { [(0, .key(true)), (0.05, .down)] + middle + [(0.95, .up)] }
        return ([("held", good),
                 ("let-go", press([(0.25, .key(false))])),
                 ("let-go-right", press([(0.25, .key(false)), (0.35, .rightDown), (0.45, .rightUp)])),
                 ("held-right", press([(0.35, .rightDown), (0.45, .rightUp)]) + [(1.05, .key(false))]),
                 ("late", [(0, .down), (0.2, .key(true)), (0.9, .up), (1.0, .key(false))])], good)
    }
    if shape.hasPrefix("lseq") || shape.hasPrefix("tseq") {
        // the handover: the long press at 0.55, the tap at 0.15
        let long = shape.hasPrefix("lseq")
        let body: Steps = long
            ? [(0.05, .down), (0.85, .move(160)), (0.95, .move(170)), (1.05, .move(180)), (1.15, .up)]
            : [(0.05, .down), (0.15, .up), (0.35, .down), (0.45, .move(160)), (0.55, .move(170)), (0.65, .move(180)), (0.75, .up)]
        func with(_ on: TimeInterval?, _ off: TimeInterval = 1.25) -> Steps {
            guard let on else { return body }
            return (body + [(on, .key(true)), (off, .key(false))]).sorted { $0.at < $1.at }
        }
        let rest: [(String, Steps)] = long
            ? [("after-first", with(0.7)), ("mid-drag", with(0.9)), ("never", with(nil)), ("released-before", with(0, 0.3)),
               ("released-after-first", with(0, 0.7))]
            : [("after-first", with(0.25)), ("after-press", with(0.4)), ("mid-drag", with(0.5)), ("never", with(nil)),
               ("released-before", with(0, 0.1)), ("released-after-first", with(0, 0.25))]
        return ([("held", with(0))] + rest, with(0))
    }
    let good: Steps, cases: [(String, Steps)]
    if shape.hasPrefix("ctap") {
        good = withCommand(click)
        cases = [("held", good),
                 ("let-go", [(0, .key(true)), (0.05, .down), (0.15, .key(false)), (0.25, .up)]),
                 ("late", [(0, .down), (0.1, .key(true)), (0.2, .up), (0.3, .key(false))])]
    } else if shape.hasPrefix("cdouble") {
        good = withCommand([(0, .down), (0.05, .up), (0.15, .down), (0.2, .up)])
        cases = [("both", good),
                 ("first-only", [(0, .key(true)), (0.05, .down), (0.1, .up), (0.15, .key(false)), (0.2, .down), (0.25, .up)]),
                 ("second-only", [(0, .down), (0.05, .up), (0.1, .key(true)), (0.15, .down), (0.2, .up), (0.3, .key(false))])]
    } else {
        good = withCommand(move)
        cases = [("held", good),
                 ("let-go", [(0, .key(true)), (0.05, .down), (0.15, .move(160)), (0.2, .key(false)), (0.3, .move(170)), (0.4, .move(180)), (0.5, .up)]),
                 ("late", [(0, .down), (0.1, .move(160)), (0.15, .key(true)), (0.25, .move(170)), (0.35, .move(180)), (0.45, .up), (0.55, .key(false))]),
                 ("let-go-and-back", [(0, .key(true)), (0.05, .down), (0.15, .move(160)), (0.2, .key(false)), (0.3, .move(170)), (0.35, .key(true)),
                                      (0.45, .move(180)), (0.55, .up), (0.65, .key(false))])]
    }
    return (cases, shape.hasSuffix("-or-p") ? click : shape.hasSuffix("-or-d") ? move : good)
}

let shapes = ["tap", "long", "drag"] + ["ctap", "cdrag", "cdouble"].flatMap { s in ["-in", "-out"].flatMap { w in ["", "-or-p"].map { s + w + $0 } } }

let more = ["cdrag-in-or-d", "cdrag-out-or-d", "clong-in", "clong-out", "lseq-in", "lseq-out", "tseq-in", "tseq-out"]

@MainActor func run(_ shape: String) {
    let (cases, next) = inputs(shape)
    for (name, steps) in cases {
        let seen = Seen()
        let size = NSSize(width: 300, height: 300)
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 200, y: 200), size: size), styleMask: [.titled], backing: .buffered,
                              defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: Card(shape: shape, seen: seen))
        window.setContentSize(size)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        pump(0.5)
        for (label, steps) in [(name, steps), ("\(name)-next", next)] {
            seen.clear()
            play(window, seen, steps)
            print("risk=mixed shape=\(shape) input=\(label) | fired=\(seen.fired.isEmpty ? "none" : seen.fired.joined(separator: "+"))"
                + " state=\(seen.state) # down=\(seen.down) drag=\(seen.drag) up=\(seen.up) right=\(seen.rightDown)/\(seen.rightUp)"
                + " keys=\(seen.keys) window=\(yn(window.isKeyWindow))")
        }
        window.orderOut(nil)
        window.close()
        pump(0.1)
    }
}

@main
struct Mixed {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IOLBF, 0)
        let wanted = Array(CommandLine.arguments.dropFirst())
        if wanted == ["list"] { print(shapes.joined(separator: "\n")); exit(0) }
        if wanted == ["more"] { print(more.joined(separator: "\n")); exit(0) }
        guard !wanted.isEmpty, wanted.allSatisfy((shapes + more).contains) else {
            print("usage: mixed list | mixed SHAPE...")
            exit(2)
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + 30 + 30 * Double(wanted.count)) {
            print("no end in time")
            exit(3)
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        pump(1)
        wanted.forEach { run($0) }
        print("done")
        exit(0)
    }
}
