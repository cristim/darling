// Three things that may change when SwiftUI treats a program as linked with macOS 15 or later. Public API, our own views.
// The same source runs on a Mac (its output is the table to judge by) and in Darling. It clicks and scrolls by itself.
// One line per case: "risk=... case | answers # numbers". The numbers are for reading and are not judged.
//   cover  a drawn view in front of a ScrollView with a Button and a card. Covers that the grid click kit has already
//          (platform views, a group of opacity 0, an empty hosting view) are not here
//   tap    onTapGesture on a card that holds an AppKit view, or on a parent of that card; clicks on the view and beside it
//   keep   300 items whose cells keep @State: does it survive scrolling away and back, and 20 updates in between
// usage: risks [cover|tap|keep]   exit 0: all cases ran, 3: no end after 5 minutes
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

@MainActor func views(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap { views($0) } }

@MainActor func show<Content: View>(_ size: NSSize, _ root: Content, _ body: (NSWindow, NSView) -> Void) {
    let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 200, y: 200), size: size), styleMask: [.titled], backing: .buffered,
                          defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: root)
    window.setContentSize(size)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    pump(0.6)
    body(window, window.contentView!)
    window.orderOut(nil)
    window.close()
    pump(0.1)
}

var eventNumber = 0

/// Both events are queued before the first is sent: a button waits for the release in a loop of its own.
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

// MARK: - cover

final class Counts { var button = 0; var card = 0; var view = 0; var tap = 0 }

enum Cover: String, CaseIterable {
    case none, opaque, clear, faint, colorDisabled, shapeDisabled, textDisabled, groupDisabled, colorHidden, colorNotEnabled

    @MainActor @ViewBuilder var view: some View {
        switch self {
        case .none: EmptyView()
        case .opaque: Color.white
        case .clear: Color.clear
        case .faint: Color.red.opacity(0)
        case .colorDisabled: Color.red.allowsHitTesting(false)
        case .shapeDisabled: RoundedRectangle(cornerRadius: 8).fill(Color.red).allowsHitTesting(false)
        case .textDisabled:
            Text("our cover").frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.red).allowsHitTesting(false)
        case .groupDisabled: ZStack { Color.green; Text("our cover") }.allowsHitTesting(false)
        case .colorHidden: Color.red.hidden()
        case .colorNotEnabled: Color.red.disabled(true)
        }
    }
}

// From the top: a button 0..60, a card 60..200, then filler. The window is 300 by 240.
struct Covered: View {
    let cover: Cover
    let counts: Counts
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Button(action: { counts.button += 1 }) {
                    Color.orange.frame(width: 300, height: 60).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(Color.blue).frame(width: 300, height: 140).onTapGesture { counts.card += 1 }
                Color.gray.frame(width: 300, height: 1000)
            }
        }
        .frame(width: 300, height: 240)
        .overlay { cover.view }
    }
}

@MainActor func coverCases() {
    for cover in Cover.allCases {
        let counts = Counts()
        show(NSSize(width: 300, height: 240), Covered(cover: cover, counts: counts)) { window, content in
            let middle = NSPoint(x: 150, y: 120)
            let hit = content.superview!.hitTest(content.superview!.convert(middle, from: nil))
            let inScroll = sequence(first: hit, next: { $0?.superview }).prefix { $0 != nil }.contains { $0 is NSScrollView }
            click(window, NSPoint(x: 150, y: 210))
            click(window, middle)
            // Where the wheel goes is where the hit test says, so there is no wheel event here.
            print("risk=cover cover=\(cover.rawValue) | hitInScroll=\(yn(inScroll)) button=\(yn(counts.button > 0)) card=\(yn(counts.card > 0))"
                + " # hit=\(hit.map { String(String(describing: type(of: $0)).prefix { $0 != "<" }) } ?? "nil")")
        }
    }
}

// MARK: - tap

enum Inner: String, CaseIterable { case none, handles, handlesAndPasses, ignores, button }

final class MouseView: NSView {
    var counts: Counts!
    var passes = false
    override func mouseDown(with event: NSEvent) {
        counts.view += 1
        if passes { super.mouseDown(with: event) }
    }
}

final class Target: NSObject {
    let counts: Counts
    init(_ counts: Counts) { self.counts = counts }
    @objc func press(_ sender: Any?) { counts.view += 1 }
}

struct InnerView: NSViewRepresentable {
    let inner: Inner
    let counts: Counts
    func makeCoordinator() -> Target { Target(counts) }
    func makeNSView(context: Context) -> NSView {
        switch inner {
        case .handles, .handlesAndPasses:
            let view = MouseView(frame: .zero)
            view.counts = counts
            view.passes = inner == .handlesAndPasses
            return view
        case .button: return NSButton(title: "ours", target: context.coordinator, action: #selector(Target.press(_:)))
        case .none, .ignores: return NSView(frame: .zero)
        }
    }
    func updateNSView(_ view: NSView, context: Context) {}
}

// A card of 200 by 200 in a window of 300 by 300; the AppKit view, 100 by 40, is in the card's middle.
struct TapCard: View {
    let inner: Inner
    let onParent: Bool
    let counts: Counts

    private var card: some View {
        ZStack {
            Color.yellow
            if inner != .none { InnerView(inner: inner, counts: counts).frame(width: 100, height: 40) }
        }
        .frame(width: 200, height: 200)
    }

    var body: some View {
        if onParent {
            VStack { card }.frame(width: 300, height: 300).contentShape(Rectangle()).onTapGesture { counts.tap += 1 }
        } else {
            card.onTapGesture { counts.tap += 1 }.frame(width: 300, height: 300)
        }
    }
}

@MainActor func tapCases() {
    for inner in Inner.allCases {
        for onParent in [false, true] {
            let counts = Counts()
            show(NSSize(width: 300, height: 300), TapCard(inner: inner, onParent: onParent, counts: counts)) { window, _ in
                for (place, point) in [("view", NSPoint(x: 150, y: 150)), ("beside", NSPoint(x: 150, y: 80))] {
                    counts.view = 0
                    counts.tap = 0
                    click(window, point)
                    print("risk=tap inner=\(inner.rawValue) gesture=\(onParent ? "parent" : "card") click=\(place)"
                        + " | tap=\(yn(counts.tap > 0)) viewGotIt=\(yn(counts.view > 0)) # taps=\(counts.tap) view=\(counts.view)")
                }
            }
        }
    }
}

// MARK: - keep

final class Cells {
    static var made = 0
    static var appeared: [Int: Int] = [:]
    static var disappeared: [Int: Int] = [:]
    static var count: [Int: () -> Void] = [:]
    static var update: () -> Void = {}
    static func next() -> Int { made += 1; return made }
    static func clear() { made = 0; appeared = [:]; disappeared = [:]; count = [:]; update = {} }
}

/// Says from inside the window which cell is there and with which state.
struct Marker: NSViewRepresentable {
    final class MarkerView: NSView {
        var number = 0, token = 0, count = 0
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
    let number: Int, token: Int, count: Int
    func makeNSView(context: Context) -> MarkerView { MarkerView(frame: .zero) }
    func updateNSView(_ view: MarkerView, context: Context) {
        view.number = number
        view.token = token
        view.count = count
    }
}

struct Cell: View {
    let number: Int
    /// Another number for each new state, so a cell that was made again shows.
    @State private var token = Cells.next()
    @State private var count = 0
    var body: some View {
        Text("\(number): \(count)")
            .frame(width: 90, height: 40)
            .background(Color.green)
            .background(Marker(number: number, token: token, count: count))
            .onAppear {
                Cells.appeared[number, default: 0] += 1
                Cells.count[number] = { count += 1 }
            }
            .onDisappear { Cells.disappeared[number, default: 0] += 1 }
    }
}

enum Container: String, CaseIterable { case grid, list, stack }

struct Items: View {
    let container: Container
    @State private var updates = 0
    var body: some View {
        VStack(spacing: 0) {
            Text("updates \(updates)").frame(height: 20)
            switch container {
            case .grid:
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(95)), count: 3)) {
                        ForEach(0 ..< 300, id: \.self) { Cell(number: $0) }
                    }
                }
            case .list: List { ForEach(0 ..< 300, id: \.self) { Cell(number: $0) } }
            case .stack: ScrollView { VStack { ForEach(0 ..< 300, id: \.self) { Cell(number: $0) } } }
            }
        }
        .frame(width: 340, height: 400)
        .onAppear { Cells.update = { updates += 1 } }
    }
}

/// The cells that are fully inside the visible part of the scroll view.
@MainActor func visible(_ scroll: NSScrollView) -> [Int: Marker.MarkerView] {
    let area = scroll.contentView.convert(scroll.contentView.bounds, to: nil)
    var found: [Int: Marker.MarkerView] = [:]
    for case let marker as Marker.MarkerView in views(scroll) where !marker.isHiddenOrHasHiddenAncestor {
        let frame = marker.convert(marker.bounds, to: nil)
        if frame.height > 1, area.contains(frame) { found[marker.number] = marker }
    }
    return found
}

@MainActor func scroll(_ view: NSScrollView, to y: CGFloat) {
    view.contentView.scroll(to: NSPoint(x: view.contentView.bounds.minX, y: y))
    view.reflectScrolledClipView(view.contentView)
    pump(0.5)
}

func share(_ part: Int, of all: Int) -> String { part == all ? "all" : part == 0 ? "none" : "some" }

@MainActor func keepCases() {
    for container in Container.allCases {
        for (away, updates) in [(false, 20), (true, 0), (true, 20)] {
            Cells.clear()
            let name = "risk=keep in=\(container.rawValue) away=\(yn(away)) updates=\(updates)"
            show(NSSize(width: 340, height: 400), Items(container: container)) { _, content in
                guard let view = views(content).compactMap({ $0 as? NSScrollView }).first else { print("\(name) | noScrollView=yes"); return }
                let start = view.contentView.bounds.minY
                let first = visible(view)
                for number in first.keys { Cells.count[number]?() }
                pump(0.4)
                let before = visible(view).mapValues { (token: $0.token, count: $0.count) }
                let appeared = Cells.appeared, disappeared = Cells.disappeared
                if away { scroll(view, to: (view.contentView.subviews.first?.bounds.height ?? 0) * 0.7) }
                let moved = abs(view.contentView.bounds.minY - start) > 1000
                let there = visible(view).count
                for _ in 0 ..< updates {
                    Cells.update()
                    pump(0.05)
                }
                let gone = before.keys.filter { Cells.disappeared[$0, default: 0] > disappeared[$0, default: 0] }.count
                let thereAfter = visible(view).count
                if away { scroll(view, to: start) }
                let after = visible(view)
                let shown = before.keys.filter { after[$0] != nil }.count
                let kept = before.filter { after[$0.key]?.token == $0.value.token && after[$0.key]?.count == $0.value.count }.count
                let again = before.keys.filter { Cells.appeared[$0, default: 0] > appeared[$0, default: 0] }.count
                let counted = before.values.filter { $0.count == 1 }.count
                print("\(name) | cells=\(yn(!before.isEmpty)) counted=\(share(counted, of: before.count)) moved=\(yn(moved))"
                    + " filledThere=\(yn(there > 0 && thereAfter >= there)) shownAfter=\(share(shown, of: before.count))"
                    + " stateKept=\(share(kept, of: before.count)) disappeared=\(share(gone, of: before.count))"
                    + " appearedAgain=\(share(again, of: before.count))"
                    + " # cells=\(before.count) shown=\(shown) kept=\(kept) there=\(there),\(thereAfter) gone=\(gone) again=\(again) made=\(Cells.made)")
            }
        }
    }
}

@main
struct Risks {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IOLBF, 0)
        DispatchQueue.global().asyncAfter(deadline: .now() + 300) {
            print("no end after 5 minutes")
            exit(3)
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        pump(1)
        let only = CommandLine.arguments.dropFirst().first
        if only == nil || only == "cover" { coverCases() }
        if only == nil || only == "tap" { tapCases() }
        if only == nil || only == "keep" { keepCases() }
        print("done")
        exit(0)
    }
}
