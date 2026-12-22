// NavigationSplitView with two columns. Needs a window server. Run once per mode:
//   (no argument)  both columns follow the parent, the sidebar follows the
//                  binding, a real drag moves and then collapses it
//   hidden         starts with detailOnly and a column width: the sidebar stays
//                  hidden and gets its width when first shown
//   narrow         an ideal width below the default minimum, with no min
//   nested         a split view in the detail column keeps its widths to itself
//   probe-env      the checks of no argument, with more readers of the environment
// toggleSidebar: sent to nil is not part of this program.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "columns"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_split_view" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var writes: [NavigationSplitViewVisibility] = []
var sidebarValue = ""
var detailValue = ""
var setName: (String) -> Void = { _ in }
var setLabel: (String) -> Void = { _ in }
var setVisibility: (NavigationSplitViewVisibility) -> Void = { _ in }
var incrementShared: () -> Void = {}

struct LabelKey: EnvironmentKey {
    static let defaultValue = "none"
}

extension EnvironmentValues {
    var label: String {
        get { self[LabelKey.self] }
        set { self[LabelKey.self] = newValue }
    }
}

struct Column: View {
    let name: String
    @Binding var shared: Int
    let report: (String) -> Void
    @Environment(\.label) private var label

    var body: some View {
        report("\(name) \(label) \(shared)")
        return Color.gray
            .toolbar {
                ToolbarItem { Color.blue.frame(width: 20, height: 20) }
            }
    }
}

struct Columns: View {
    let name: String
    @Binding var visibility: NavigationSplitViewVisibility
    // The parent only passes this on.
    @State private var shared = 0
    @Environment(\.label) private var label

    var body: some View {
        // Read only here, so the other modes get no dependency on the label.
        if mode == "probe-env" { print("probe-env: columns parent \(label)") }
        return NavigationSplitView(columnVisibility: $visibility) {
            Column(name: name, shared: $shared) { sidebarValue = $0 }
                .navigationSplitViewColumnWidth(min: 150, ideal: 260, max: 400)
                .onAppear { incrementShared = { shared += 1 } }
        } detail: {
            Column(name: name, shared: $shared) { detailValue = $0 }
        }
    }
}

struct Root: View {
    @State private var name = "a"
    @State private var label = "x"
    @State private var visibility: NavigationSplitViewVisibility = mode == "hidden" ? .detailOnly : .all

    var body: some View {
        Columns(name: name, visibility: Binding(
            get: { visibility },
            set: { writes.append($0); visibility = $0 }
        ))
        .environment(\.label, label)
        .frame(width: 700, height: 400)
        .onAppear {
            setName = { name = $0 }
            setLabel = { label = $0 }
            setVisibility = { visibility = $0 }
        }
    }
}

/// Reads what a column reads, without a column's toolbar item.
struct LabelReader: View {
    let name: String
    @Environment(\.label) private var label

    var body: some View {
        print("probe-env: scroll view reader \(name) \(label)")
        return Color.gray.frame(width: 80, height: 20)
    }
}

struct EnvironmentProbe: NSViewRepresentable {
    @Environment(\.self) private var environment

    func makeNSView(context: Context) -> NSView { NSView(frame: .zero) }

    func updateNSView(_ view: NSView, context: Context) {
        print("probe-env: representable \(environment.label)")
    }
}

/// Root with two more readers to the right of the split view, which keeps its size.
struct ProbeRoot: View {
    @State private var name = "a"
    @State private var label = "x"
    @State private var visibility: NavigationSplitViewVisibility = .all

    var body: some View {
        HStack(spacing: 0) {
            Columns(name: name, visibility: Binding(
                get: { visibility },
                set: { writes.append($0); visibility = $0 }
            ))
            .frame(width: 700, height: 400)
            VStack(spacing: 0) {
                ScrollView { LabelReader(name: name) }
                    .frame(width: 100, height: 100)
                EnvironmentProbe()
                    .frame(width: 100, height: 20)
            }
        }
        .environment(\.label, label)
        .onAppear {
            setName = { name = $0 }
            setLabel = { label = $0 }
            setVisibility = { visibility = $0 }
        }
    }
}

struct ProbeApp: App {
    var body: some Scene {
        WindowGroup {
            ProbeRoot()
        }
    }
}

struct NestedRoot: View {
    var body: some View {
        NavigationSplitView {
            Color.gray
        } detail: {
            NavigationSplitView {
                Color.green.navigationSplitViewColumnWidth(160)
            } detail: {
                Color.blue.navigationSplitViewColumnWidth(min: 170, ideal: 180)
            }
        }
        .frame(width: 700, height: 400)
    }
}

struct NarrowRoot: View {
    var body: some View {
        NavigationSplitView(columnVisibility: Binding(get: { .all }, set: { writes.append($0) })) {
            Color.gray.navigationSplitViewColumnWidth(ideal: 60)
        } detail: {
            Color.blue
        }
        .frame(width: 700, height: 400)
    }
}

struct NarrowApp: App {
    var body: some Scene {
        WindowGroup {
            NarrowRoot()
        }
    }
}

struct ColumnsApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

struct NestedApp: App {
    var body: some Scene {
        WindowGroup {
            NestedRoot()
        }
    }
}

// The outer split view comes first.
func splitViews(in view: NSView) -> [NSSplitView] {
    ((view as? NSSplitView).map { [$0] } ?? []) + view.subviews.flatMap { splitViews(in: $0) }
}

func sidebar(_ splitView: NSSplitView) -> NSView {
    splitView.arrangedSubviews[0]
}

func width(_ splitView: NSSplitView) -> CGFloat {
    sidebar(splitView).frame.width
}

func isCollapsed(_ splitView: NSSplitView) -> Bool {
    splitView.isSubviewCollapsed(sidebar(splitView))
}

func near(_ a: CGFloat, _ b: CGFloat) -> Bool {
    abs(a - b) <= 2
}

var eventNumber = 0
var eventTime = 0.0

func mouseEvent(_ type: NSEvent.EventType, at location: NSPoint, in window: NSWindow) -> NSEvent {
    eventNumber += 1
    eventTime += 1
    let event: NSEvent? = NSEvent.mouseEvent(
        with: type, location: location, modifierFlags: [],
        timestamp: eventTime, windowNumber: window.windowNumber, context: nil,
        eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1
    )
    guard let event else {
        print("FAIL: no mouse event")
        exit(1)
    }
    return event
}

/// Prints what takes a press at `start`, found the way NSWindow.sendEvent does it.
func printHitTest(_ window: NSWindow, _ splitView: NSSplitView, at start: NSPoint) {
    let hit: NSView? = window.contentView?.superview?.hitTest(start)
    let target = hit.map { String(describing: type(of: $0)) } ?? "nil"
    print("info: press at \(start): key window \(window.isKeyWindow), hit \(target), split view \(type(of: splitView)) \(splitView.frame)")
}

/// Presses on the divider, moves to `position` in the split view and releases, through the window.
func dragDivider(_ splitView: NSSplitView, to position: CGFloat, then body: @escaping () -> Void) {
    guard let window = splitView.window else { finish() }
    let middle = splitView.bounds.height / 2
    let start = splitView.convert(NSPoint(x: width(splitView), y: middle), to: nil)
    let end = splitView.convert(NSPoint(x: position, y: middle), to: nil)
    // Outside the dispatch block, so that the main queue is not held by the drag.
    let press = Timer(timeInterval: 0, repeats: false) { _ in
        printHitTest(window, splitView, at: start)
        // Queued first: the split view reads them while it handles the press.
        NSApp.postEvent(mouseEvent(.leftMouseDragged, at: end, in: window), atStart: false)
        NSApp.postEvent(mouseEvent(.leftMouseUp, at: end, in: window), atStart: false)
        window.sendEvent(mouseEvent(.leftMouseDown, at: start, in: window))
    }
    RunLoop.current.add(press, forMode: .common)
    after(2, body)
}

func checkColumns(_ window: NSWindow, _ splitView: NSSplitView) {
    check(splitView.isVertical && splitView.arrangedSubviews.count == 2, "two columns side by side")
    print("info: split view \(splitView.frame.size), sidebar \(width(splitView))")
    check(near(width(splitView), 260), "the sidebar has its ideal width")
    check(sidebarValue == "a x 0" && detailValue == "a x 0", "both columns show their content")
    let items = window.toolbar?.items().count ?? 0
    check(items == 2, "both columns' toolbar items are in the window (\(items))")
    setName("b")
    after(1) {
        check(sidebarValue == "b x 0" && detailValue == "b x 0", "both columns follow the parent")
        setLabel("y")
        after(1) {
            print("info: columns \"\(sidebarValue)\" \"\(detailValue)\"")
            check(sidebarValue == "b y 0" && detailValue == "b y 0", "an environment change reaches both columns")
            incrementShared()
            after(1) {
                print("info: columns \"\(sidebarValue)\" \"\(detailValue)\"")
                check(sidebarValue == "b y 1" && detailValue == "b y 1", "both columns follow state the parent does not read")
                check(writes.isEmpty, "unrelated updates do not write the binding (\(writes.count))")
                checkBinding(splitView)
            }
        }
    }
}

func checkBinding(_ splitView: NSSplitView) {
    setVisibility(.detailOnly)
    after(1) {
        check(isCollapsed(splitView), "detailOnly hides the sidebar")
        setVisibility(.all)
        after(1) {
            check(!isCollapsed(splitView) && near(width(splitView), 260), "all shows the sidebar again")
            check(writes.isEmpty, "changing the binding does not write it (\(writes.count))")
            checkDrag(splitView)
        }
    }
}

func checkDrag(_ splitView: NSSplitView) {
    dragDivider(splitView, to: 200) {
        print("info: sidebar after drag \(width(splitView))")
        check(near(width(splitView), 200), "a drag moves the divider")
        check(writes.isEmpty, "a drag that leaves the sidebar shown does not write")
        setName("c")
        after(2) {
            check(detailValue.hasPrefix("c ") && near(width(splitView), 200), "the dragged width survives an update")
            dragDivider(splitView, to: 10) {
                check(isCollapsed(splitView), "dragging past half the minimum hides the sidebar")
                check(writes == [.detailOnly], "the drag writes detailOnly once (\(writes.count))")
                finish()
            }
        }
    }
}

func checkHidden(_ splitView: NSSplitView) {
    check(isCollapsed(splitView), "the sidebar starts hidden")
    check(writes.isEmpty, "starting hidden does not write (\(writes.count))")
    setName("b")
    after(1) {
        check(isCollapsed(splitView), "the width does not show the sidebar")
        setVisibility(.all)
        after(2) {
            print("info: sidebar when shown \(width(splitView))")
            check(!isCollapsed(splitView) && near(width(splitView), 260), "the sidebar gets its ideal width when shown")
            check(writes.isEmpty, "showing it does not write (\(writes.count))")
            finish()
        }
    }
}

func checkNested(_ views: [NSSplitView]) {
    check(views.count == 2, "two split views (\(views.count))")
    guard views.count == 2 else { finish() }
    print("info: outer sidebar \(width(views[0])), inner sidebar \(width(views[1]))")
    check(near(width(views[1]), 160), "the inner sidebar has its width")
    check(near(width(views[0]), 200), "the outer sidebar keeps the default width")
    let item = (views[0].delegate as? NSSplitViewController)?.splitViewItems[1]
    check(item.map { $0.minimumThickness < 0 } == true, "the outer detail column has no minimum of its own")
    finish()
}

func checkNarrow(_ splitView: NSSplitView) {
    print("info: narrow sidebar \(width(splitView))")
    check(!isCollapsed(splitView) && near(width(splitView), 60), "a small ideal width keeps the sidebar shown")
    check(writes.isEmpty, "and does not write the binding (\(writes.count))")
    finish()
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
        let views = splitViews(in: content)
        guard let splitView = views.first else {
            print("FAIL: no split view")
            exit(1)
        }
        switch mode {
        case "hidden":
            checkHidden(splitView)
        case "narrow":
            checkNarrow(splitView)
        case "nested":
            checkNested(views)
        default:
            checkColumns(window, splitView)
        }
    }
}

if mode == "narrow" {
    NarrowApp.main()
} else if mode == "nested" {
    NestedApp.main()
} else if mode == "probe-env" {
    ProbeApp.main()
} else {
    ColumnsApp.main()
}
