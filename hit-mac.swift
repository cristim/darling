// What does hitTest answer for an NSHostingView that is a plain subview of an NSView, over another NSView? Public
// AppKit and SwiftUI only; prints our own words.
import AppKit
import SwiftUI

final class NilView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
final class SelfView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { self }
}
struct NilRepresentable: NSViewRepresentable {
    func makeNSView(context: Context) -> NilView { NilView() }
    func updateNSView(_ view: NilView, context: Context) {}
}
struct SelfRepresentable: NSViewRepresentable {
    func makeNSView(context: Context) -> SelfView { SelfView() }
    func updateNSView(_ view: SelfView, context: Context) {}
}

enum Overlay {
    case none
    case plain
    case hosted(() -> NSView)
}

func hosted<V: View>(_ view: V) -> Overlay { .hosted { NSHostingView(rootView: view) } }

let cases: [(String, Overlay, Bool)] = [
    ("control-nothing-on-top", .none, false),
    ("control-plain-view-on-top", .plain, false),
    ("color-clear", hosted(Color.clear), false),
    ("emptyview", hosted(EmptyView()), false),
    ("text", hosted(Text("Text")), false),
    ("text-beside", hosted(Text("Text")), true),
    ("button", hosted(Button("Button") {}), false),
    ("button-beside", hosted(Button("Button") {}), true),
    ("color-red", hosted(Color.red), false),
    ("color-clear-contentshape", hosted(Color.clear.contentShape(Rectangle())), false),
    ("color-red-nohittesting", hosted(Color.red.allowsHitTesting(false)), false),
    ("representable-nil", hosted(NilRepresentable()), false),
    ("representable-self", hosted(SelfRepresentable()), false),
]

func run(_ index: Int, in window: NSWindow) {
    guard index < cases.count else {
        print("DONE")
        exit(0)
    }
    let (name, overlay, beside) = cases[index]
    let container = window.contentView!
    let frame = NSRect(x: 100, y: 100, width: 200, height: 200)
    let below = NSView(frame: frame)
    container.addSubview(below)
    var top: NSView?
    switch overlay {
    case .none:
        break
    case .plain:
        top = NSView(frame: frame)
    case .hosted(let make):
        top = make()
        top!.frame = frame
    }
    if let top = top { container.addSubview(top) }
    container.layoutSubtreeIfNeeded()
    window.displayIfNeeded()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
        let point = beside ? NSPoint(x: frame.minX + 20, y: frame.minY + 20) : NSPoint(x: frame.midX, y: frame.midY)
        // hitTest takes the point in the superview's coordinates.
        let hit = container.hitTest(container.convert(point, to: container.superview))
        let answer: String
        if hit == nil {
            answer = "nil"
        } else if hit === below {
            answer = "below"
        } else if let top = top, hit === top {
            answer = "top"
        } else if hit is NilView || hit is SelfView {
            answer = "representable-view"
        } else if let top = top, hit!.isDescendant(of: top) {
            answer = "inside-top"
        } else if hit === container {
            answer = "container"
        } else {
            answer = "other"
        }
        print("CASE mac-\(name) = \(answer)")
        top?.removeFromSuperview()
        below.removeFromSuperview()
        run(index + 1, in: window)
    }
}

setvbuf(stdout, nil, _IONBF, 0)
alarm(60)
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 400, height: 400), styleMask: [.titled],
                      backing: .buffered, defer: false)
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
DispatchQueue.main.asyncAfter(deadline: .now() + 1) { run(0, in: window) }
app.run()
