// Which closures run in chains of tap gestures, in what order and when. Public API, our own views; the same source runs on a
// Mac and in Darling. One line per input: "risk=chain shape=... input=... | fired=... # numbers"; the numbers are not judged.
// Names of the shapes: d double tap, c tap with command, s tap with shift, p plain tap, joined by exclusively(before:) in that order.
//   right  d.exclusively(before: c.exclusively(before: p))     left  d.exclusively(before: c).exclusively(before: p)
//   in     TapGesture().onEnded {}.modifiers(.command)         out   TapGesture().modifiers(.command).onEnded {}
// Inputs: plain and again in one window; command, shift, double each in a new one. fired: names in order, or none.
// Numbers: milliseconds from the last release to each closure, presses and releases taken from the queue, the modifiers
// they carried, whether the window was key and whether the press hit a view.
// usage: chains list | chains SHAPE... | chains page | chains wait
//   SHAPE...  one shape in a window of its own, clicked by posted events
//   page      all shapes side by side in one window, each in a hosting view of its own, clicked by posted events
//   wait      the same page, but the clicks come from outside. Lines for whoever clicks: "target INDEX X Y" (pixels from the top
//             left of the screen), then "click INPUT CLICKS KEY", at which the page waits for the clicks.
// CHAINS_LOG: a file for the output, instead of stdout.
import AppKit
import SwiftUI

func yn(_ value: Bool) -> String { value ? "yes" : "no" }

final class Seen {
    var fired: [(name: String, at: TimeInterval)] = []
    var lastUp: TimeInterval = 0
    var down = 0, up = 0
    var flags: UInt = 0
    var hit = false
    var firstDown: TimeInterval = 0, lastDown: TimeInterval = 0
    func fire(_ name: String) { fired.append((name, ProcessInfo.processInfo.systemUptime)) }
    func clear() { fired = []; lastUp = 0; down = 0; up = 0; flags = 0; hit = false; firstDown = 0; lastDown = 0 }
}

@MainActor func next(_ until: Date) -> NSEvent? {
    #if DARLING // cocotron's header lacks the Swift name
    NSApp.nextEvent(matchingMask: -1, until: until, inMode: .default, dequeue: true)
    #else
    NSApp.nextEvent(matching: .any, until: until, inMode: .default, dequeue: true)
    #endif
}

@MainActor func pump(_ seconds: TimeInterval, _ seen: Seen? = nil) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        guard let event = next(Date(timeIntervalSinceNow: 0.01)) else { continue }
        if let seen, event.type == .leftMouseDown {
            seen.down += 1
            seen.flags |= event.modifierFlags.intersection([.command, .shift]).rawValue
            seen.hit = event.window?.contentView?.hitTest(event.locationInWindow) != nil
        }
        if let seen, event.type == .leftMouseUp {
            seen.up += 1
            seen.lastUp = ProcessInfo.processInfo.systemUptime
        }
        NSApp.sendEvent(event)
    }
}

// The parts. Each function keeps its concrete type: no AnyGesture, which could change what is measured.
struct Parts {
    let seen: Seen
    var d: some Gesture<Void> { TapGesture(count: 2).onEnded { seen.fire("double") } }
    var p: some Gesture<Void> { TapGesture().onEnded { seen.fire("plain") } }
    func inside(_ keys: EventModifiers, _ name: String) -> some Gesture<Void> { TapGesture().onEnded { seen.fire(name) }.modifiers(keys) }
    func outside(_ keys: EventModifiers, _ name: String) -> some Gesture<Void> { TapGesture().modifiers(keys).onEnded { seen.fire(name) } }
}

extension View {
    @ViewBuilder func three<A: Gesture, B: Gesture, C: Gesture>(_ a: A, _ b: B, _ c: C, left: Bool) -> some View {
        if left {
            gesture(a.exclusively(before: b).exclusively(before: c))
        } else {
            gesture(a.exclusively(before: b.exclusively(before: c)))
        }
    }

    @ViewBuilder func ordered<D: Gesture, C: Gesture, P: Gesture>(_ order: String, _ d: D, _ c: C, _ p: P, left: Bool) -> some View {
        switch order {
        case "dcp": three(d, c, p, left: left)
        case "dpc": three(d, p, c, left: left)
        case "cdp": three(c, d, p, left: left)
        case "cpd": three(c, p, d, left: left)
        case "pdc": three(p, d, c, left: left)
        default: three(p, c, d, left: left)
        }
    }
}

let orders = ["dcp", "dpc", "cdp", "cpd", "pdc", "pcd"]
/// Shapes with the modified tap written both ways.
let bothWays = ["cp", "dcsp", "dscp", "csp", "csdp", "inner-d.cp", "outer-d.cp", "parent-gesture", "parent-high", "high-dcp",
                "d-with-cp", "c-with-p", "focused", "onDrag", "grid", "grid-magnify", "grid-high-magnify"]
/// Controls and the chain that reads the value instead.
let alone = ["p", "d", "dp", "c-in", "c-out", "values"]
let shapes = alone + orders.flatMap { o in ["right", "left"].flatMap { n in ["in", "out"].map { "\(o)-\(n)-\($0)" } } }
    + bothWays.flatMap { s in ["in", "out"].map { "\(s)-\($0)" } }

struct FocusCard<C: Gesture>: View {
    let parts: Parts
    let c: C
    @FocusState private var focus: Int?
    var body: some View {
        Color.yellow
            .focusable()
            .focused($focus, equals: 1)
            .gesture(parts.d.exclusively(before: c.exclusively(before: TapGesture().onEnded {
                parts.seen.fire("plain")
                focus = 1
            })))
            .onChange(of: focus) { _, now in if now == 1 { parts.seen.fire("focus") } }
    }
}

struct Card: View {
    let shape: String
    let parts: Parts

    /// The shapes that exist in both ways; c and s are the modified taps.
    @ViewBuilder private func make<C: Gesture, S: Gesture>(_ name: String, _ c: C, _ s: S) -> some View where C.Value == Void, S.Value == Void {
        let d = parts.d, p = parts.p
        let base = Color.yellow
        switch name {
        case "cp": base.gesture(c.exclusively(before: p))
        case "dcsp": base.gesture(d.exclusively(before: c.exclusively(before: s.exclusively(before: p))))
        case "dscp": base.gesture(d.exclusively(before: s.exclusively(before: c.exclusively(before: p))))
        case "csp": base.gesture(c.exclusively(before: s.exclusively(before: p)))
        case "csdp": base.gesture(c.exclusively(before: s.exclusively(before: d.exclusively(before: p))))
        default: wrapped(name, c)
        }
    }

    @ViewBuilder private func wrapped<C: Gesture>(_ name: String, _ c: C) -> some View where C.Value == Void {
        let d = parts.d, p = parts.p, seen = parts.seen
        let base = Color.yellow
        let chain = d.exclusively(before: c.exclusively(before: p))
        switch name {
        case "inner-d.cp": base.onTapGesture(count: 2) { seen.fire("double") }.gesture(c.exclusively(before: p))
        case "outer-d.cp": base.gesture(c.exclusively(before: p)).onTapGesture(count: 2) { seen.fire("double") }
        case "parent-gesture": VStack { base.onTapGesture { seen.fire("child") } }.gesture(chain)
        case "parent-high": VStack { base.onTapGesture { seen.fire("child") } }.highPriorityGesture(chain)
        case "high-dcp": base.highPriorityGesture(chain)
        case "d-with-cp": base.gesture(d.simultaneously(with: c.exclusively(before: p)))
        case "c-with-p": base.gesture(c.simultaneously(with: p))
        default: placed(name, c)
        }
    }

    @ViewBuilder private func placed<C: Gesture>(_ name: String, _ c: C) -> some View where C.Value == Void {
        let chain = parts.d.exclusively(before: c.exclusively(before: parts.p))
        let magnify = MagnificationGesture().onChanged { _ in parts.seen.fire("magnify") }
        switch name {
        case "focused": FocusCard(parts: parts, c: c)
        case "onDrag": Color.yellow.onDrag { NSItemProvider(object: "card" as NSString) }.gesture(chain)
        case "grid": grid { Color.yellow.frame(height: 300).gesture(chain) }
        case "grid-magnify": grid { Color.yellow.frame(height: 300).gesture(chain) }.gesture(magnify)
        case "grid-high-magnify": grid { Color.yellow.frame(height: 300).gesture(chain) }.highPriorityGesture(magnify)
        default: Text("no such shape").onAppear { print("no such shape: \(shape)"); exit(2) }
        }
    }

    private func grid<V: View>(@ViewBuilder _ card: @escaping () -> V) -> some View {
        ScrollView { LazyVGrid(columns: [GridItem(.flexible())], spacing: 0) { ForEach(0 ..< 4, id: \.self) { _ in card() } } }
    }

    @ViewBuilder private var simple: some View {
        let base = Color.yellow, seen = parts.seen
        switch shape {
        case "p": base.gesture(parts.p)
        case "d": base.gesture(parts.d)
        case "dp": base.gesture(parts.d.exclusively(before: parts.p))
        case "c-in": base.gesture(parts.inside(.command, "command"))
        case "c-out": base.gesture(parts.outside(.command, "command"))
        default:
            base.gesture(TapGesture(count: 2).exclusively(before: TapGesture().modifiers(.command).exclusively(before: TapGesture())).onEnded {
                switch $0 {
                case .first: seen.fire("double")
                case .second(.first): seen.fire("command")
                case .second(.second): seen.fire("plain")
                }
            })
        }
    }

    var body: some View {
        let words = shape.split(separator: "-").map(String.init)
        if alone.contains(shape) {
            simple
        } else if words.count == 3, orders.contains(words[0]) {
            if words[2] == "in" {
                Color.yellow.ordered(words[0], parts.d, parts.inside(.command, "command"), parts.p, left: words[1] == "left")
            } else {
                Color.yellow.ordered(words[0], parts.d, parts.outside(.command, "command"), parts.p, left: words[1] == "left")
            }
        } else if words.last == "in" {
            make(words.dropLast().joined(separator: "-"), parts.inside(.command, "command"), parts.inside(.shift, "shift"))
        } else {
            make(words.dropLast().joined(separator: "-"), parts.outside(.command, "command"), parts.outside(.shift, "shift"))
        }
    }
}

var eventNumber = 0

@MainActor func play(_ window: NSWindow, _ seen: Seen, clicks: Int, _ flags: NSEvent.ModifierFlags) {
    for i in 0 ..< clicks {
        for (offset, type) in [(0.0, NSEvent.EventType.leftMouseDown), (0.05, .leftMouseUp)] {
            let timer = Timer(timeInterval: 0.01 + Double(i) * 0.12 + offset, repeats: false) { _ in
                if type == .leftMouseDown { eventNumber += 1 }
                let event = NSEvent.mouseEvent(
                    with: type, location: NSPoint(x: 150, y: 150), modifierFlags: flags, timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber, clickCount: i + 1,
                    pressure: type == .leftMouseUp ? 0 : 1)!
                NSApp.postEvent(event, atStart: false)
            }
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    pump(1.3, seen)
}

@MainActor let windows: [[(name: String, clicks: Int, flags: NSEvent.ModifierFlags)]] = [
    [("plain", 1, []), ("again", 1, [])], [("command", 1, .command)], [("shift", 1, .shift)], [("double", 2, [])],
]

@MainActor func run(_ shape: String) {
    for inputs in windows {
        let seen = Seen()
        let size = NSSize(width: 300, height: 300)
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 200, y: 200), size: size), styleMask: [.titled], backing: .buffered,
                              defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: Card(shape: shape, parts: Parts(seen: seen)).frame(width: 300, height: 300))
        window.setContentSize(size)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        pump(0.5)
        for input in inputs {
            seen.clear()
            play(window, seen, clicks: input.clicks, input.flags)
            report(shape, input.name, seen, window)
        }
        window.orderOut(nil)
        window.close()
        pump(0.1)
    }
}

@MainActor func report(_ shape: String, _ input: String, _ seen: Seen, _ window: NSWindow) {
    let names = seen.fired.map(\.name).joined(separator: "+")
    let times = seen.fired.map { "\($0.name)@\(Int((($0.at - seen.lastUp) * 1000).rounded()))" }.joined(separator: " ")
    print("risk=chain shape=\(shape) input=\(input) | fired=\(names.isEmpty ? "none" : names) # \(times) down=\(seen.down)"
        + " up=\(seen.up) flags=\(seen.flags) key=\(yn(window.isKeyWindow)) hit=\(yn(seen.hit))"
        + " between=\(Int(((seen.lastDown - seen.firstDown) * 1000).rounded()))")
}

/// All shapes in one window, one click (or double click) after the other.
@MainActor func page(outside: Bool) {
    let cell = NSSize(width: 100, height: 84), columns = 8
    let rows = (shapes.count + columns - 1) / columns
    let size = NSSize(width: cell.width * CGFloat(columns), height: cell.height * CGFloat(rows))
    for (number, inputs) in windows.enumerated() {
        let seen = shapes.map { _ in Seen() }
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 40, y: 40), size: size), styleMask: [.titled], backing: .buffered,
                              defer: false)
        window.isReleasedWhenClosed = false
        let content = NSView(frame: NSRect(origin: .zero, size: size))
        var centres: [NSPoint] = []
        for (i, shape) in shapes.enumerated() {
            let frame = NSRect(x: CGFloat(i % columns) * cell.width + 3, y: CGFloat(i / columns) * cell.height + 3,
                               width: cell.width - 6, height: cell.height - 6)
            let host = NSHostingView(rootView: Card(shape: shape, parts: Parts(seen: seen[i])).frame(width: frame.width, height: frame.height))
            host.frame = frame
            content.addSubview(host)
            centres.append(NSPoint(x: frame.midX, y: frame.midY))
        }
        window.contentView = content
        window.setContentSize(size)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        pump(0.6)
        if outside {
            let top = NSScreen.screens.first?.frame.maxY ?? 0
            for (i, centre) in centres.enumerated() {
                let point = window.convertToScreen(NSRect(origin: centre, size: .zero)).origin
                print("target \(i) \(Int(point.x)) \(Int(top - point.y))")
            }
        }
        for input in inputs {
            seen.forEach { $0.clear() }
            let each = input.clicks == 2 ? 0.3 : 0.16
            if outside {
                print("click \(input.name) \(input.clicks) \(input.flags == .command ? "command" : input.flags == .shift ? "shift" : "none")")
            } else {
                for (i, centre) in centres.enumerated() {
                    for click in 0 ..< input.clicks {
                        for (offset, type) in [(0.0, NSEvent.EventType.leftMouseDown), (0.05, .leftMouseUp)] {
                            let timer = Timer(timeInterval: 0.01 + Double(i) * each + Double(click) * 0.12 + offset, repeats: false) { _ in
                                if type == .leftMouseDown { eventNumber += 1 }
                                let event = NSEvent.mouseEvent(
                                    with: type, location: centre, modifierFlags: input.flags,
                                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
                                    eventNumber: eventNumber, clickCount: click + 1, pressure: type == .leftMouseUp ? 0 : 1)!
                                NSApp.postEvent(event, atStart: false)
                            }
                            RunLoop.main.add(timer, forMode: .common)
                        }
                    }
                }
            }
            // until every click was released, and a second more; clicks that never come end the wait, not the page
            let end = Date(timeIntervalSinceNow: 5 + each * Double(shapes.count))
            var at = -1 // the cell under the last press
            while Date() < end, seen.contains(where: { $0.up < input.clicks }) { pumpPage(0.05, seen, content, &at, cell, columns) }
            pumpPage(0.9, seen, content, &at, cell, columns)
            for (i, shape) in shapes.enumerated() { report(shape, input.name, seen[i], window) }
        }
        window.orderOut(nil)
        window.close()
        pump(0.1)
        print("page \(number)")
    }
}

@MainActor func pumpPage(_ seconds: TimeInterval, _ seen: [Seen], _ content: NSView, _ at: inout Int, _ cell: NSSize, _ columns: Int) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        guard let event = next(Date(timeIntervalSinceNow: 0.01)) else { continue }
        let now = ProcessInfo.processInfo.systemUptime
        if event.type == .leftMouseDown, event.window === content.window {
            let p = event.locationInWindow
            at = Int(p.y / cell.height) * columns + Int(p.x / cell.width)
            if seen.indices.contains(at) {
                let one = seen[at]
                one.down += 1
                one.flags |= event.modifierFlags.intersection([.command, .shift]).rawValue
                one.hit = content.hitTest(p).map { $0 !== content } ?? false
                if one.down == 1 { one.firstDown = now }
                one.lastDown = now
            }
        }
        if event.type == .leftMouseUp, seen.indices.contains(at) {
            seen[at].up += 1
            seen[at].lastUp = now
        }
        NSApp.sendEvent(event)
    }
}

@main
struct Chains {
    @MainActor static func main() {
        if let log = ProcessInfo.processInfo.environment["CHAINS_LOG"], freopen(log, "w", stdout) == nil { exit(5) }
        setvbuf(stdout, nil, _IOLBF, 0)
        let wanted = Array(CommandLine.arguments.dropFirst())
        if wanted == ["list"] { print(shapes.joined(separator: "\n")); exit(0) }
        let paged = wanted == ["page"] || wanted == ["wait"]
        guard paged || !wanted.isEmpty && wanted.allSatisfy(shapes.contains) else {
            print("usage: chains list | chains SHAPE... | chains page | chains wait")
            exit(2)
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + (paged ? 200 : 30 + 15 * Double(wanted.count))) {
            print("no end in time")
            exit(3)
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        pump(1)
        if paged { page(outside: wanted == ["wait"]) } else { wanted.forEach { run($0) } }
        print("done")
        exit(0)
    }
}
