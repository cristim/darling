// Link buttons, brightness, drawingGroup, a rectangular container shape and
// interactiveDismissDisabled in one window. Needs a window server. Take a
// screenshot at "info: screenshot now": an orange square with a white center (drawingGroup), a
// lighter red square next to a plain red one (brightness, expected to look the
// same on Darling, whose CALayer ignores filters), a square with square
// corners (container shape), a label in the accent color (link).
// firstTextLineCenter has no public declaration, so it is not used here.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_small_body" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var appeared = false
var linkRuns = 0
var popoverContentShown = false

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

struct Corners: View {
    var body: some View {
        if #available(macOS 26.0, *) {
            ContainerRelativeShape()
                .fill(Color.blue)
                .modifier(_ContainerRoundedRectangularShapeModifier(shape: Rectangle()))
                .containerShape(RoundedRectangle(cornerRadius: 30))
        }
    }
}

struct Root: View {
    @State private var showsPopover = false

    var body: some View {
        VStack(spacing: 12) {
            Button(action: { linkRuns += 1 }) {
                Text("A link button").frame(width: 200, height: 30)
            }
            .buttonStyle(.link)
            .background(Marker(name: "link"))
            HStack(spacing: 12) {
                ZStack {
                    Color.orange
                    Color.white.frame(width: 20, height: 20)
                }
                .frame(width: 60, height: 60)
                .drawingGroup(opaque: true)
                Color.red.frame(width: 60, height: 60)
                Color.red.frame(width: 60, height: 60).brightness(0.3)
                Corners().frame(width: 60, height: 60)
            }
            Button(action: { showsPopover.toggle() }) {
                Text("Popover").frame(width: 120, height: 30)
            }
            .background(Marker(name: "toggle"))
            .popover(isPresented: $showsPopover) {
                Text("Stays open")
                    .padding()
                    .interactiveDismissDisabled()
                    .onAppear { popoverContentShown = true }
            }
        }
        .padding()
        .onAppear { appeared = true }
    }
}

struct SmallBodyApp: App {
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
func click(_ name: String, in content: NSView) {
    guard let window = content.window, let marker = markers(in: content).first(where: { $0.name == name }) else {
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

/// The popover is private to the view in the framework that presents it.
func popover(in view: NSView) -> NSPopover? {
    if let popover = Mirror(reflecting: view).descendant("popover") as? NSPopover {
        return popover
    }
    return view.subviews.lazy.compactMap { popover(in: $0) }.first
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
        check(appeared, "the body was evaluated")
        print("info: screenshot now")
        after(5) {
            click("link", in: content)
            after(1) {
                check(linkRuns == 1, "clicking the link button runs its action (\(linkRuns))")
                click("toggle", in: content)
                after(2) {
                    let presented = popover(in: content)
                    check(popoverContentShown && presented != nil, "the button opens the popover")
                    print("info: behavior=\(presented.map { String($0.behavior.rawValue) } ?? "none")")
                    check(presented?.behavior == .applicationDefined, "the popover has the application defined behavior")
                    finish()
                }
            }
        }
    }
}

SmallBodyApp.main()
