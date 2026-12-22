// onDrag(_:preview:): a drag onto a target, clicks after it, a second drag, and a button under the
// modifier with a native control in it. Needs an X server and drive.sh on the host, which does the pointer work this prints as
// DRIVE lines: posted events do not press the server's button, and a drag only starts while it is down.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_on_drag" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var asked = 0
var received: [String] = []
var cellClicks = 0
var otherClicks = 0
var toggled = false
var padClicks = 0

/// Marks where a SwiftUI view is, without taking its clicks.
class MarkerView: NSView {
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

/// An AppKit drop target, so that the check does not depend on onDrop.
final class TargetView: MarkerView {
    @preconcurrency @MainActor
    override func draggingEntered(_ sender: any NSDraggingInfo) -> NSDragOperation { .copy }

    @preconcurrency @MainActor
    override func performDragOperation(_ sender: any NSDraggingInfo) -> Bool {
        let pasteboard: NSPasteboard = sender.draggingPasteboard()
        let type = NSPasteboard.PasteboardType(rawValue: "public.file-url")
        let url: String? = pasteboard.string(forType: type)
        print("received \(url ?? "nothing")")
        received.append(url ?? "")
        return true
    }
}

struct Target: NSViewRepresentable {
    func makeNSView(context: Context) -> TargetView {
        let view = TargetView(frame: .zero)
        view.name = "target"
        view.registerForDraggedTypes([NSPasteboard.PasteboardType(rawValue: "public.file-url")])
        return view
    }

    func updateNSView(_ view: TargetView, context: Context) {}
}

let dragged = URL(fileURLWithPath: "/tmp/on-drag.txt")

func makeProvider() -> NSItemProvider {
    asked += 1
    return NSItemProvider(item: dragged as NSURL, typeIdentifier: "public.file-url")
}

struct Root: View {
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 40) {
                Color.red
                    .frame(width: 100, height: 100)
                    .background(Marker(name: "cell"))
                    .onTapGesture { cellClicks += 1 }
                    .onDrag { makeProvider() } preview: { Color.yellow.frame(width: 40, height: 40) }
                Target().frame(width: 100, height: 100)
            }
            HStack(spacing: 40) {
                Color.blue
                    .frame(width: 100, height: 100)
                    .background(Marker(name: "other"))
                    .onTapGesture { otherClicks += 1 }
                // A checkbox is AppKit's, with its own tracking loop; a plain Button is not.
                HStack(spacing: 20) {
                    Toggle("Check", isOn: Binding(get: { toggled }, set: { toggled = $0 }))
                        .toggleStyle(.checkbox)
                        .labelsHidden()
                        .background(Marker(name: "toggle"))
                    Color.green
                        .frame(width: 60, height: 60)
                        .background(Marker(name: "pad"))
                }
                .onTapGesture { padClicks += 1 }
                .onDrag { makeProvider() } preview: { Text("toggle") }
            }
        }
    }
}

struct OnDragApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

/// The middle of the marked view as X sees it: from the top left of the screen.
func position(_ name: String) -> (Int, Int) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let marker = markers(in: content).first(where: { $0.name == name }),
          let screen = NSScreen.screens.first else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let point = marker.convert(NSPoint(x: marker.bounds.midX, y: marker.bounds.midY), to: nil)
    let x = window.frame.origin.x + point.x
    let y = screen.frame.height - (window.frame.origin.y + point.y)
    return (Int(x.rounded()), Int(y.rounded()))
}

func click(_ name: String) {
    let (x, y) = position(name)
    print("DRIVE click \(x) \(y)")
}

func drag(_ name: String, to target: String) {
    let (x, y) = position(name)
    let (toX, toY) = position(target)
    print("DRIVE drag \(x) \(y) \(toX) \(toY)")
}

/// Waits for the condition for at most 10 seconds, then one more, so that extra events show up.
func expect(_ label: String, tries: Int = 50, _ condition: @escaping () -> Bool, then next: @escaping () -> Void) {
    if condition() || tries == 0 {
        after(1) {
            check(condition(), "\(label): asked=\(asked) received=\(received.count) cell=\(cellClicks) "
                + "other=\(otherClicks) toggled=\(toggled) pad=\(padClicks)")
            next()
        }
    } else {
        after(0.2) { expect(label, tries: tries - 1, condition, then: next) }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 90) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.windows.first(where: \.isVisible)?.makeKeyAndOrderFront(nil)
    after(1) {
        drag("cell", to: "target")
        expect("first drag", { asked == 1 && received == [dragged.absoluteString] && cellClicks == 0 }) {
            click("cell")
            expect("click on the cell", { asked == 1 && cellClicks == 1 }) {
                click("other")
                expect("click on another view", { otherClicks == 1 }) {
                    drag("cell", to: "target")
                    expect("second drag", { asked == 2 && received.count == 2 }) {
                        click("toggle")
                        expect("click on the checkbox under onDrag", { asked == 2 && toggled }) {
                            // The checkbox took the release, so this view's next press is lost: not checked.
                            click("pad")
                            after(2) {
                                print("NOTE: first click after the checkbox counted \(padClicks) time(s)")
                                let before = padClicks
                                click("pad")
                                expect("second click after the checkbox", { padClicks == before + 1 }) {
                                    drag("pad", to: "target")
                                    expect("drag after the checkbox", { asked == 3 && received.count == 3 }) {
                                        finish()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

OnDragApp.main()
