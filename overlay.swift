// SwiftUI content drawn over a text field or a list, inside a card with a tap: who gets a click. Public API, our
// own views. Clicks are real mouse events. Prints roles and yes or no.
import AppKit
import SwiftUI

func yn(_ value: Bool) -> String { value ? "yes" : "no" }

@MainActor func pump(_ seconds: TimeInterval) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        if let event = NSApp.nextEvent(matching: .any, until: Date(timeIntervalSinceNow: 0.02), inMode: .default, dequeue: true) {
            NSApp.sendEvent(event)
        }
    }
}

final class Counts { var over = 0; var card = 0 }

enum Overlay: String, CaseIterable {
    case none, plainButton, borderedButton, tap, deadPlaceholder, deadColor, livePlaceholder, strokeBorder, clearTap, gapButton
}
enum Under: String, CaseIterable { case textField, list }

struct Card: View {
    let under: Under
    let overlay: Overlay
    let counts: Counts
    @State private var text = ""

    var body: some View {
        ZStack {
            Color.yellow
            switch under {
            case .textField:
                TextField("", text: $text)
                    .frame(width: 200, height: 30)
                    .overlay(alignment: .trailing) { content }
            case .list:
                List { Text("row a"); Text("row b") }
                    .frame(width: 200, height: 200)
                    .overlay(alignment: .bottomTrailing) { content }
            }
        }
        .frame(width: 300, height: 300)
        .onTapGesture { counts.card += 1 }
    }

    @ViewBuilder var content: some View {
        switch overlay {
        case .none: EmptyView()
        case .plainButton:
            Button(action: { counts.over += 1 }) { Color.red.frame(width: 40, height: 24).contentShape(Rectangle()) }
                .buttonStyle(.plain)
        case .borderedButton:
            Button("ok") { counts.over += 1 }.buttonStyle(.bordered).frame(width: 40, height: 24)
        case .tap: Color.red.frame(width: 40, height: 24).onTapGesture { counts.over += 1 }
        case .deadPlaceholder: Text("our hint").frame(width: 80, height: 24).allowsHitTesting(false)
        case .deadColor: Color.red.frame(width: 40, height: 24).allowsHitTesting(false)
        case .livePlaceholder: Text("our hint").frame(width: 80, height: 24)
        case .strokeBorder: RoundedRectangle(cornerRadius: 4).stroke(Color.red)
        case .clearTap: Color.clear.frame(width: 40, height: 24).contentShape(Rectangle()).onTapGesture { counts.over += 1 }
        case .gapButton:
            // The click lands in the gap right of the text, where nothing is drawn.
            Button(action: { counts.over += 1 }) { HStack { Text("a"); Spacer() }.frame(width: 80, height: 24).contentShape(Rectangle()) }
                .buttonStyle(.plain)
        }
    }
}

@MainActor func click(_ window: NSWindow, _ point: NSPoint) {
    let screen = window.convertPoint(toScreen: point)
    let at = CGPoint(x: screen.x, y: NSScreen.screens[0].frame.height - screen.y)
    for type in [CGEventType.leftMouseDown, .leftMouseUp] {
        CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: at, mouseButton: .left)?.post(tap: .cghidEventTap)
        // Both are posted before either is taken: a text view waits for the release in a loop of its own.
        usleep(80_000)
    }
    pump(0.7)
}

@MainActor func run(_ under: Under, _ overlay: Overlay) {
    let counts = Counts()
    let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 300, height: 300), styleMask: [.titled], backing: .buffered,
                          defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: Card(under: under, overlay: overlay, counts: counts))
    window.setContentSize(NSSize(width: 300, height: 300))
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    pump(0.8)
    // Over the overlay: the trailing end of the field, or the lower right corner of the list.
    let point = under == .textField ? NSPoint(x: 230, y: 150) : NSPoint(x: 230, y: 64)
    window.makeFirstResponder(nil)
    pump(0.2)
    click(window, point)
    let first = window.firstResponder
    let focus = first is NSText ? "text" : first is NSTableView ? "table" : "other"
    let over = counts.over, card = counts.card
    click(window, NSPoint(x: 150, y: 20))
    print("under=\(under.rawValue) overlay=\(overlay.rawValue) key=\(yn(window.isKeyWindow)) | overlayFired=\(yn(over > 0))"
        + " cardTap=\(yn(card > 0)) focus=\(focus) # besideTap=\(yn(counts.card > card))")
    window.orderOut(nil)
    window.close()
    pump(0.2)
}

@main
struct Probe {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IOLBF, 0)
        DispatchQueue.global().asyncAfter(deadline: .now() + 240) { print("no end"); exit(3) }
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.finishLaunching()
        pump(1)
        print("may-post-events=\(yn(CGPreflightPostEventAccess()))")
        for under in Under.allCases {
            for overlay in Overlay.allCases { run(under, overlay) }
        }
        print("done")
        exit(0)
    }
}
