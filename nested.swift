// Who gets a click when a gesture sits on the parent of a container, on a card with a disabled control, and on a Control click.
// Public API, our own views and text; the same source runs on a Mac and in Darling. One line per click:
//   "risk=... case | order=..."   what fired, in order ("none"); the text after " # " is not judged
// usage: nested PART   a process each; ends with rc 3 after 3 minutes
import AppKit
import SwiftUI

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
    static var order: [String] = []
    static func say(_ what: String) { order.append(what) }
}

/// Says where something is. It lies behind it and takes no clicks.
struct Marker: NSViewRepresentable {
    final class MarkerView: NSView {
        var name = ""
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
    let name: String
    func makeNSView(context: Context) -> MarkerView { MarkerView(frame: .zero) }
    func updateNSView(_ view: MarkerView, context: Context) { view.name = name }
}

extension View {
    func named(_ name: String) -> some View { background(Marker(name: name)) }
}

@MainActor func views(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap { views($0) } }

@MainActor func frame(_ name: String, in content: NSView) -> NSRect? {
    views(content).compactMap { $0 as? Marker.MarkerView }.first { $0.name == name }.map { $0.convert($0.bounds, to: nil) }
}

@MainActor func show<Content: View>(_ root: Content, _ body: (NSWindow, NSView) -> Void) {
    let size = NSSize(width: 700, height: 420)
    let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 150, y: 150), size: size), styleMask: [.titled], backing: .buffered,
                          defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: root.frame(width: 700, height: 420))
    window.setContentSize(size)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    pump(1)
    body(window, window.contentView!)
    window.orderOut(nil)
    window.close()
    pump(0.1)
}

var eventNumber = 0

/// Posts both events before the first is sent (a control waits for the release in its own loop), then waits long enough for a
/// single click to be told from a double click.
@MainActor func click(_ window: NSWindow, _ point: NSPoint, count: Int = 1, control: Bool = false) {
    for number in 1 ... count {
        eventNumber += 1
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            NSApp.postEvent(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: control ? .control : [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: eventNumber, clickCount: number,
                pressure: type == .leftMouseDown ? 1 : 0)!, atStart: false)
        }
    }
    pump(1)
}

@MainActor func report(_ name: String, _ window: NSWindow, _ content: NSView, _ point: NSPoint?, count: Int = 1, control: Bool = false) {
    guard let point else { print("\(name) | order=notFound"); return }
    Seen.order = []
    let hit = content.superview!.hitTest(content.superview!.convert(point, from: nil))
    click(window, point, count: count, control: control)
    print("\(name) | order=\(Seen.order.isEmpty ? "none" : Seen.order.joined(separator: ","))"
        + " # key=\(window.isKeyWindow ? "yes" : "no") at=\(Int(point.x)),\(Int(point.y))"
        + " hit=\(hit.map { String(String(describing: type(of: $0)).prefix { $0 != "<" }) } ?? "nil")")
}

// MARK: - containers

enum Box: String, CaseIterable { case plain, scroll, list, navigation, hsplit, tab, inspector }
enum Outer: String, CaseIterable { case none, tap, simultaneous, high }

struct Items: View {
    var body: some View {
        Text("text").frame(width: 120, height: 30).named("text")
        Button { Seen.say("button") } label: { Color.orange.frame(width: 120, height: 30) }.buttonStyle(.plain).named("button")
        Button("bordered") { Seen.say("bordered") }.named("bordered")
        Color.yellow.frame(width: 120, height: 30).onTapGesture { Seen.say("card") }.named("tapCard")
        Color.green.frame(width: 120, height: 30).onTapGesture(count: 2) { Seen.say("cardDouble") }.named("doubleCard")
        Color.blue.frame(width: 120, height: 30).onDrag { NSItemProvider(object: "row" as NSString) }.named("dragRow")
    }
}

struct Column: View {
    var body: some View {
        VStack(spacing: 8) {
            Items()
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct Container: View {
    let box: Box
    var body: some View {
        switch box {
        case .plain: Column()
        case .scroll: ScrollView { VStack(spacing: 8) { Items() }.frame(maxWidth: .infinity) }
        case .list: List { Items() }
        case .navigation: NavigationSplitView { Text("side") } detail: { Column().named("pane") }
        case .hsplit: HSplitView { Text("side").frame(minWidth: 100, maxHeight: .infinity); Column().named("pane") }
        case .tab: TabView { Column().named("pane").tabItem { Text("one") }; Text("other").tabItem { Text("two") } }
        case .inspector: Column().named("pane").inspector(isPresented: .constant(true)) { Text("side") }
        }
    }
}

struct Around: View {
    let box: Box
    let outer: Outer
    var body: some View {
        let inside = Container(box: box).frame(width: 660, height: 380).named("box")
        switch outer {
        case .none: inside
        case .tap: inside.onTapGesture { Seen.say("outer") }
        case .simultaneous: inside.simultaneousGesture(TapGesture().onEnded { Seen.say("outer") })
        case .high: inside.highPriorityGesture(TapGesture().onEnded { Seen.say("outer") })
        }
    }
}

@MainActor func containers(_ box: Box) {
    for outer in Outer.allCases {
        show(Around(box: box, outer: outer)) { window, content in
            let name = "risk=outer box=\(box.rawValue) outer=\(outer.rawValue)"
            let area = frame("pane", in: content) ?? frame("box", in: content)
            report("\(name) on=empty", window, content, area.map { NSPoint(x: $0.midX, y: $0.minY + 14) })
            for item in ["text", "button", "bordered", "tapCard", "doubleCard", "dragRow"] {
                let middle = frame(item, in: content).map { NSPoint(x: $0.midX, y: $0.midY) }
                report("\(name) on=\(item)", window, content, middle)
                if item == "doubleCard" { report("\(name) on=\(item) clicks=2", window, content, middle, count: 2) }
            }
        }
    }
}

// MARK: - disabled controls

final class Target: NSObject { @objc func act(_ sender: Any?) { Seen.say("control") } }

struct NativeButton: NSViewRepresentable {
    let enabled: Bool
    func makeCoordinator() -> Target { Target() }
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton(title: "ours", target: context.coordinator, action: #selector(Target.act(_:)))
        button.isEnabled = enabled
        return button
    }
    func updateNSView(_ view: NSButton, context: Context) { view.isEnabled = enabled }
}

enum Control: String, CaseIterable { case bordered, plain, menu, native, nativeByModifier }

struct ControlCard: View {
    let control: Control
    let enabled: Bool
    @ViewBuilder private var inside: some View {
        switch control {
        case .bordered: Button("ours") { Seen.say("control") }.buttonStyle(.bordered).disabled(!enabled)
        case .plain: Button { Seen.say("control") } label: { Color.orange.frame(width: 100, height: 30) }.buttonStyle(.plain).disabled(!enabled)
        case .menu: Menu("ours") { Button("item") {} }.frame(width: 100).disabled(!enabled)
        case .native: NativeButton(enabled: enabled).frame(width: 100, height: 30)
        case .nativeByModifier: NativeButton(enabled: true).frame(width: 100, height: 30).disabled(!enabled)
        }
    }
    var body: some View {
        ZStack {
            Color.yellow
            inside.named("control")
        }
        .frame(width: 300, height: 200).onTapGesture { Seen.say("card") }
    }
}

@MainActor func disabledControls() {
    for control in Control.allCases {
        for enabled in [true, false] {
            show(ControlCard(control: control, enabled: enabled)) { window, content in
                report("risk=disabled control=\(control.rawValue) enabled=\(enabled ? "yes" : "no")", window, content,
                       frame("control", in: content).map { NSPoint(x: $0.midX, y: $0.midY) })
            }
        }
    }
}

// MARK: - Control click

final class PressView: NSView {
    var passes = false
    override func mouseDown(with event: NSEvent) { Seen.say("view"); if passes { super.mouseDown(with: event) } }
}

struct Press: NSViewRepresentable {
    let passes: Bool
    func makeNSView(context: Context) -> PressView {
        let view = PressView(frame: .zero)
        view.passes = passes
        return view
    }
    func updateNSView(_ view: PressView, context: Context) {}
}

enum Pressed: String, CaseIterable { case none, passes, handles }

struct MenuCard: View {
    let pressed: Pressed
    let tap: Bool
    let menu: Bool
    @ViewBuilder private var card: some View {
        let inside = ZStack {
            Color.yellow
            if pressed != .none { Press(passes: pressed == .passes).frame(width: 100, height: 40) }
        }
        .frame(width: 300, height: 200).named("card")
        if tap { inside.onTapGesture { Seen.say("card") } } else { inside }
    }
    var body: some View {
        if menu { card.contextMenu { Button("item") { Seen.say("item") } } } else { card }
    }
}

@MainActor func controlClicks() {
    // A menu waits for the user: close it as soon as it is there.
    let token = NotificationCenter.default.addObserver(forName: NSMenu.didBeginTrackingNotification, object: nil, queue: nil) { note in
        Seen.say("menu")
        let menu = note.object as? NSMenu
        RunLoop.main.add(Timer(timeInterval: 0.2, repeats: false) { _ in menu?.cancelTracking() }, forMode: .common)
    }
    for pressed in Pressed.allCases {
        for (tap, menu) in [(true, false), (false, true), (true, true)] {
            show(MenuCard(pressed: pressed, tap: tap, menu: menu)) { window, content in
                let middle = frame("card", in: content).map { NSPoint(x: $0.midX, y: $0.midY) }
                for control in [false, true] {
                    report("risk=control view=\(pressed.rawValue) tap=\(tap ? "yes" : "no") menu=\(menu ? "yes" : "no") controlKey=\(control ? "yes" : "no")",
                           window, content, middle, control: control)
                }
            }
        }
    }
    NotificationCenter.default.removeObserver(token)
}

@main
struct Nested {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IOLBF, 0)
        let part = CommandLine.arguments.dropFirst().first ?? ""
        let box = Box(rawValue: part)
        guard box != nil || part == "disabled" || part == "control" else {
            print("usage: nested \(Box.allCases.map(\.rawValue).joined(separator: "|"))|disabled|control")
            exit(2)
        }
        DispatchQueue.global().asyncAfter(deadline: .now() + 180) {
            print("no end after 3 minutes: \(part)")
            exit(3)
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        pump(1)
        if let box { containers(box) } else if part == "disabled" { disabledControls() } else { controlClicks() }
        exit(0)
    }
}
