// When do rows of lazy containers appear and disappear, and what becomes of their state? Public API, our own views.
// 200 rows; the program scrolls, resizes, inserts and removes by itself. One line per step:
//   in=... step=... y=offset | seen: fully visible rows, built: rows with a platform view, up: appeared and not disappeared,
//   objects: living @StateObjects, bodies: body calls in this step | the events in order
// Events: A onAppear, D onDisappear, T task started, C task cancelled, O object made, X object freed; 3-9 is a run of rows.
// usage: probe [container]   exit 0: all ran, 3: no end after 12 minutes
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

@MainActor func views(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap { views($0) } }

enum Log {
    static var events: [(kind: String, row: Int)] = []
    static var bodies = 0
    static var tokens = 0
    static var up: Set<Int> = []
    static var objects: [Int: Int] = [:]
    static var add: [Int: () -> Void] = [:]
    static var scrollTo: (Int) -> Void = { _ in }
    /// Rows are twice as high from onAppear to onDisappear.
    static var grows = false

    static func note(_ kind: String, _ row: Int) {
        events.append((kind, row))
        switch kind {
        case "A": up.insert(row)
        case "D": up.remove(row)
        case "O": objects[row, default: 0] += 1
        case "X": objects[row, default: 0] -= 1
        default: break
        }
    }

    static func token() -> Int { tokens += 1; return tokens }

    static func clear() {
        events = []; bodies = 0; tokens = 0; up = []; objects = [:]; add = [:]; scrollTo = { _ in }
    }

    static func takeEvents() -> String {
        defer { events = []; bodies = 0 }
        var parts: [String] = []
        var index = 0
        while index < events.count {
            let first = events[index]
            var last = index
            var step = 0
            while last + 1 < events.count, events[last + 1].kind == first.kind {
                let next = events[last + 1].row - events[last].row
                guard abs(next) == 1, step == 0 || next == step else { break }
                step = next
                last += 1
            }
            parts.append(first.kind + (last == index ? "\(first.row)" : "\(first.row)-\(events[last].row)"))
            index = last + 1
        }
        let all = parts.joined(separator: " ")
        return all.isEmpty ? "nothing" : all.count > 900 ? String(all.prefix(900)) + " ... (\(events.count))" : all
    }
}

func ranges(_ numbers: some Sequence<Int>) -> String {
    var parts: [(Int, Int)] = []
    for number in numbers.sorted() {
        if let last = parts.last, last.1 + 1 == number { parts[parts.count - 1].1 = number } else { parts.append((number, number)) }
    }
    return parts.isEmpty ? "none" : parts.map { $0.0 == $0.1 ? "\($0.0)" : "\($0.0)-\($0.1)" }.joined(separator: ",")
}

final class RowObject: ObservableObject {
    let row: Int
    init(_ row: Int) { self.row = row; Log.note("O", row) }
    deinit { Log.note("X", row) }
}

final class Model: ObservableObject {
    @Published var rows = Array(0 ..< 200)
    @Published var tall: Set<Int> = []
    @Published var shows = true
}

/// Says from inside the window which row is there and with which state.
struct Marker: NSViewRepresentable {
    final class MarkerView: NSView {
        var row = 0, token = 0, count = 0
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
    let row: Int, token: Int, count: Int
    func makeNSView(context: Context) -> MarkerView { MarkerView(frame: .zero) }
    func updateNSView(_ view: MarkerView, context: Context) { view.row = row; view.token = token; view.count = count }
}

struct Row: View {
    let row: Int
    let isTall: Bool
    /// Another number for each new state, so a row that was made again shows.
    @State private var token = Log.token()
    @State private var count = 0
    @State private var isGrown = false
    @StateObject private var object: RowObject

    init(row: Int, isTall: Bool) {
        self.row = row
        self.isTall = isTall
        _object = StateObject(wrappedValue: RowObject(row))
    }

    var body: some View {
        let _ = Log.bodies += 1
        Text("\(row)")
            .frame(width: 40, height: isTall ? 120 : isGrown ? 80 : 40)
            .background(Color.green)
            .background(Marker(row: object.row, token: token, count: count))
            .onAppear {
                Log.note("A", row)
                Log.add[row] = { count += 1 }
                if Log.grows { isGrown = true }
            }
            .onDisappear {
                Log.note("D", row)
                if Log.grows { isGrown = false }
            }
            .task {
                Log.note("T", row)
                do { try await Task.sleep(nanoseconds: 3_600_000_000_000) } catch { Log.note("C", row) }
            }
    }
}

enum Container: String, CaseIterable {
    case vstack, hstack, grid, listPlain, listSidebar, listSections, navigationStack, tabView, sections, plainStack, growingStack, growingList
}

struct Rows: View {
    let rows: [Int]
    let tall: Set<Int>
    var body: some View { ForEach(rows, id: \.self) { Row(row: $0, isTall: tall.contains($0)) } }
}

struct Root: View {
    let container: Container
    @ObservedObject var model: Model

    private var rows: Rows { Rows(rows: model.rows, tall: model.tall) }

    private func section(_ number: Int) -> Rows {
        Rows(rows: model.rows.filter { ($0 >= 1000 ? 0 : $0 / 20) == number }, tall: model.tall)
    }

    private var column: some View { ScrollView { LazyVStack(spacing: 0) { rows } } }

    @ViewBuilder private var content: some View {
        switch container {
        case .vstack, .growingStack: column
        case .hstack: ScrollView(.horizontal) { LazyHStack(spacing: 0) { rows } }
        case .grid: ScrollView { LazyVGrid(columns: Array(repeating: GridItem(.fixed(60), spacing: 0), count: 3), spacing: 0) { rows } }
        case .listPlain, .growingList: List { rows }.listStyle(.plain)
        case .listSidebar: List { rows }.listStyle(.sidebar)
        case .listSections:
            List { ForEach(0 ..< 10, id: \.self) { number in Section(header: Text("s\(number)")) { section(number) } } }.listStyle(.plain)
        case .navigationStack: NavigationStack { column }
        case .tabView: TabView { column.tabItem { Text("one") }; Text("other").tabItem { Text("two") } }
        case .sections:
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(0 ..< 10, id: \.self) { number in Section(header: Text("s\(number)")) { section(number) } }
                }
            }
        case .plainStack: ScrollView { VStack(spacing: 0) { rows } }
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) { if model.shows { content } }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onAppear { Log.scrollTo = { proxy.scrollTo($0) } }
        }
    }
}

@MainActor final class Run {
    let container: Container
    let model = Model()
    let window: NSWindow
    var tokens: [Int: (token: Int, count: Int)] = [:]

    init(_ container: Container) {
        self.container = container
        Log.grows = container == .growingStack || container == .growingList
        let size = NSSize(width: 400, height: 400)
        window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 100, y: 100), size: size),
                          styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: Root(container: container, model: model))
        window.setContentSize(size)
    }

    var scroll: NSScrollView? {
        views(window.contentView!).compactMap { $0 as? NSScrollView }.first { scroll in
            views(scroll).contains { $0 is Marker.MarkerView }
        }
    }

    var markers: [Marker.MarkerView] { scroll.map { views($0).compactMap { $0 as? Marker.MarkerView } } ?? [] }

    var seen: [Marker.MarkerView] {
        guard let scroll else { return [] }
        let area = scroll.contentView.convert(scroll.contentView.bounds, to: nil)
        return markers.filter { marker in
            let frame = marker.convert(marker.bounds, to: nil)
            return !marker.isHiddenOrHasHiddenAncestor && frame.width > 1 && area.contains(frame)
        }
    }

    func step(_ name: String, wait: TimeInterval = 0.5, _ action: () -> Void = {}) {
        action()
        pump(wait)
        let bounds = scroll?.contentView.bounds ?? .zero
        let offset = Int((container == .hstack ? bounds.minX : bounds.minY).rounded())
        print("in=\(container.rawValue) step=\(name) y=\(offset) | seen=\(ranges(seen.map(\.row))) built=\(ranges(markers.map(\.row)))"
            + " up=\(ranges(Log.up)) objects=\(ranges(Log.objects.filter { $0.value > 0 }.keys)) bodies=\(Log.bodies) | \(Log.takeEvents())")
    }

    func move(to offset: CGFloat) {
        guard let scroll else { return }
        let clip = scroll.contentView
        clip.scroll(to: container == .hstack ? NSPoint(x: offset, y: clip.bounds.minY) : NSPoint(x: clip.bounds.minX, y: offset))
        scroll.reflectScrolledClipView(clip)
    }

    func state(_ name: String) {
        let now = Dictionary(seen.map { ($0.row, (token: $0.token, count: $0.count)) }, uniquingKeysWith: { first, _ in first })
        let same = tokens.filter { now[$0.key]?.token == $0.value.token && now[$0.key]?.count == $0.value.count }.keys
        let new = tokens.filter { entry in now[entry.key].map { $0.token != entry.value.token || $0.count != entry.value.count } ?? false }.keys
        print("in=\(container.rawValue) state=\(name) | noted=\(ranges(tokens.keys)) kept=\(ranges(same)) lost=\(ranges(new)) tokens=\(Log.tokens)")
    }

    func run() {
        step("start", wait: 1) { window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true) }
        guard let scroll else { print("in=\(container.rawValue) no scroll view"); return }
        let start = container == .hstack ? scroll.contentView.bounds.minX : scroll.contentView.bounds.minY
        step("count") { for row in Log.up where row < 10 { Log.add[row]?() } }
        tokens = Dictionary(seen.map { ($0.row, (token: $0.token, count: $0.count)) }, uniquingKeysWith: { first, _ in first })
        for number in 1 ... 12 { step("down\(number)") { move(to: start + CGFloat(number) * 50) } }
        for number in 1 ... 12 { step("up\(number)") { move(to: start + CGFloat(12 - number) * 50) } }
        state("afterSteps")
        step("toEnd", wait: 1) { Log.scrollTo(199) }
        step("rest", wait: 2)
        step("toStart", wait: 1) { Log.scrollTo(0) }
        state("afterJump")
        step("toMiddle", wait: 1) { Log.scrollTo(100) }
        step("toStart2", wait: 1) { Log.scrollTo(0) }
        state("afterJump2")
        step("larger") { window.setContentSize(NSSize(width: 600, height: 600)) }
        step("smaller") { window.setContentSize(NSSize(width: 400, height: 400)) }
        step("insertTop") { model.rows.insert(contentsOf: 1000 ..< 1003, at: 0) }
        step("removeTop") { model.rows.removeFirst(3) }
        step("removeSeen") { model.rows.removeAll { (2 ... 4).contains($0) } }
        step("toMiddle2", wait: 1) { Log.scrollTo(100) }
        step("removeAway") { model.rows.removeAll { (0 ... 1).contains($0) || $0 == 190 } }
        step("insertAway") { model.rows.insert(contentsOf: 1003 ..< 1006, at: 0) }
        step("tallSeen") { model.tall = [100, 101] }
        step("shortSeen") { model.tall = [] }
        step("removeAll") { model.shows = false }
        window.orderOut(nil)
        window.close()
        window.contentView = nil
        pump(0.3)
        Log.clear()
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
DispatchQueue.global().asyncAfter(deadline: .now() + 720) {
    print("no end after 12 minutes")
    exit(3)
}
MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()
    pump(1)
    let only = CommandLine.arguments.dropFirst().first
    for container in Container.allCases where only == nil || only == container.rawValue { Run(container).run() }
    print("done")
    exit(0)
}
