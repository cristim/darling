// Edge cases of lazy containers: rows without height, containers out of sight, containers in rows. Public API, our own views.
// One line per step: case=... step=... y=offset doc=height | up: appeared and not disappeared | the events in order
// Events: A onAppear, D onDisappear, T task started, C task cancelled. Rows are numbers; s, m, e are the rows without height at the
// start, in the middle and at the end; o5 is an outer row, 5.3 is inner row 3 of outer row 5. 3-9 is a run.
// Last line of a case: how often each row got A/D/T/C.
// usage: probe   exit 0: all ran, 3: no end after 12 minutes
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

let startRow = 10000, middleRow = 20000, endRow = 30000, outerRow = 40000, innerRow = 100_000

func name(_ row: Int) -> String {
    switch row {
    case ..<startRow: return "\(row)"
    case ..<middleRow: return "s\(row - startRow)"
    case ..<endRow: return "m\(row - middleRow)"
    case ..<outerRow: return "e\(row - endRow)"
    case ..<innerRow: return "o\(row - outerRow)"
    default: return "\((row - innerRow) / 100).\((row - innerRow) % 100)"
    }
}

func run(_ first: Int, _ last: Int) -> String { first == last ? name(first) : "\(name(first))-\(name(last))" }

func ranges(_ numbers: some Sequence<Int>) -> String {
    var parts: [(Int, Int)] = []
    for number in numbers.sorted() {
        if let last = parts.last, last.1 + 1 == number { parts[parts.count - 1].1 = number } else { parts.append((number, number)) }
    }
    return parts.isEmpty ? "none" : parts.map { run($0.0, $0.1) }.joined(separator: ",")
}

enum Log {
    static var events: [(kind: String, row: Int)] = []
    static var up: Set<Int> = []
    static var counts: [Int: [String: Int]] = [:]
    /// Late events of an earlier case do not count.
    static var generation = 0

    static func note(_ kind: String, _ row: Int, _ from: Int) {
        guard from == generation else { return }
        events.append((kind, row))
        counts[row, default: [:]][kind, default: 0] += 1
        if kind == "A" { up.insert(row) }
        if kind == "D" { up.remove(row) }
    }

    static func clear() { events = []; up = []; counts = [:]; generation += 1 }

    static func takeEvents() -> String {
        defer { events = [] }
        var parts: [String] = []
        var index = 0
        while index < events.count {
            let first = events[index]
            var last = index, step = 0
            while last + 1 < events.count, events[last + 1].kind == first.kind {
                let next = events[last + 1].row - events[last].row
                guard abs(next) == 1, step == 0 || next == step else { break }
                step = next
                last += 1
            }
            parts.append(first.kind + run(first.row, events[last].row))
            index = last + 1
        }
        return parts.isEmpty ? "nothing" : parts.joined(separator: " ")
    }

    static func summary() -> String {
        let groups = Dictionary(grouping: counts.keys) { row in
            ["A", "D", "T", "C"].map { "\(counts[row]![$0] ?? 0)" }.joined(separator: "/")
        }
        return groups.sorted { $0.value.min()! < $1.value.min()! }.map { "\(ranges($0.value)): \($0.key)" }.joined(separator: "  ")
    }
}

struct Noted: ViewModifier {
    let row: Int
    let generation = Log.generation
    func body(content: Content) -> some View {
        content
            .onAppear { Log.note("A", row, generation) }
            .onDisappear { Log.note("D", row, generation) }
            .task {
                Log.note("T", row, generation)
                do { try await Task.sleep(nanoseconds: 3_600_000_000_000) } catch { Log.note("C", row, generation) }
            }
    }
}

/// A row of 40 points or of another height.
struct Row: View {
    let row: Int
    var width: CGFloat = 40
    var height: CGFloat = 40
    var body: some View { Color.green.frame(width: width, height: height).modifier(Noted(row: row)) }
}

enum Zero: String, CaseIterable { case clear0, clear1, empty, condition }

struct ZeroRow: View {
    let row: Int
    let zero: Zero
    var isLoading = false
    var body: some View {
        switch zero {
        case .clear0: Color.clear.frame(height: 0).modifier(Noted(row: row))
        case .clear1: Color.clear.frame(height: 1).modifier(Noted(row: row)) // to compare with
        case .empty: EmptyView().modifier(Noted(row: row))
        case .condition: Group { if isLoading { Text("loading") } }.modifier(Noted(row: row))
        }
    }
}

enum Kind: String, CaseIterable {
    case vstack, grid
    var columns: Int { self == .vstack ? 1 : 3 }
}

struct Lazy<Content: View>: View {
    let kind: Kind
    @ViewBuilder let content: Content
    var body: some View {
        switch kind {
        case .vstack: LazyVStack(spacing: 0) { content }
        case .grid: LazyVGrid(columns: Array(repeating: GridItem(.fixed(120), spacing: 0), count: 3), spacing: 0) { content }
        }
    }
}

@MainActor final class Case {
    let title: String
    let window: NSWindow

    init(_ title: String, _ root: some View) {
        self.title = title
        let size = NSSize(width: 400, height: 400)
        window = NSWindow(contentRect: NSRect(origin: NSPoint(x: 100, y: 100), size: size),
                          styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: root.frame(width: 400, height: 400))
        window.setContentSize(size)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        step("start", wait: 0.8)
    }

    var scrolls: [NSScrollView] { views(window.contentView!).compactMap { $0 as? NSScrollView } }
    var documentHeight: CGFloat { scrolls.first?.contentView.subviews.first?.frame.height ?? 0 }

    func step(_ name: String, wait: TimeInterval = 0.3) {
        pump(wait)
        let y = scrolls.first?.contentView.bounds.minY ?? 0
        print("case=\(title) step=\(name) y=\(Int(y.rounded())) doc=\(Int(documentHeight.rounded())) | up=\(ranges(Log.up)) | \(Log.takeEvents())")
    }

    func move(_ y: CGFloat) {
        guard let scroll = scrolls.first else { return }
        scroll.contentView.scroll(to: NSPoint(x: scroll.contentView.bounds.minX, y: y))
        scroll.reflectScrolledClipView(scroll.contentView)
        step("to\(Int(y))")
    }

    /// Scrolls the topmost visible inner scroll view sideways.
    func moveInner(_ x: CGFloat) {
        guard let outer = scrolls.first else { return }
        let area = outer.contentView.convert(outer.contentView.bounds, to: nil)
        let inner = scrolls.dropFirst().filter { area.intersects($0.convert($0.bounds, to: nil)) }
            .max { $0.convert($0.bounds, to: nil).maxY < $1.convert($1.bounds, to: nil).maxY }
        guard let inner else { print("case=\(title) no inner scroll view"); return }
        inner.contentView.scroll(to: NSPoint(x: x, y: inner.contentView.bounds.minY))
        inner.reflectScrolledClipView(inner.contentView)
        step("inner\(Int(x))")
    }

    func innerOffsets() {
        let offsets = scrolls.dropFirst().map { Int($0.contentView.bounds.minX.rounded()) }.filter { $0 != 0 }
        print("case=\(title) inner offsets that are not 0: \(offsets)")
    }

    func end() {
        print("case=\(title) counts A/D/T/C | \(Log.summary())")
        window.orderOut(nil)
        window.close()
        window.contentView = nil
        Log.clear()
        pump(0.2)
    }
}

// MARK: - The cases

@MainActor func zeroCases(_ kind: Kind) {
    let count = 30 * kind.columns
    for zero in Zero.allCases {
        let run = Case("zero.\(zero.rawValue).\(kind.rawValue)", ScrollView {
            Lazy(kind: kind) {
                ForEach(0 ..< kind.columns, id: \.self) { ZeroRow(row: startRow + $0, zero: zero) }
                ForEach(0 ..< count, id: \.self) { Row(row: $0) }
                ForEach(0 ..< kind.columns, id: \.self) { ZeroRow(row: middleRow + $0, zero: zero) }
                ForEach(count ..< 2 * count, id: \.self) { Row(row: $0) }
                ZeroRow(row: endRow, zero: zero)
            }
        })
        for y in [1, 20, 60, 1, 0] { run.move(CGFloat(y)) }
        // The middle marker is at 1200: it touches the lower edge at 800 and the upper edge at 1200.
        for y in [780, 799, 800, 801, 820, 1000, 1199, 1200, 1201, 1220, 1200, 1199, 801, 800, 799, 780] { run.move(CGFloat(y)) }
        for y in [1900, 1980, 1999, 2000, 1999, 1960, 2000, 0] { run.move(CGFloat(y)) }
        run.end()
        let short = Case("zeroShort.\(zero.rawValue).\(kind.rawValue)", ScrollView {
            Lazy(kind: kind) {
                ForEach(0 ..< 3, id: \.self) { Row(row: $0) }
                ZeroRow(row: endRow, zero: zero)
            }
        })
        short.end()
        let only = Case("zeroOnly.\(zero.rawValue).\(kind.rawValue)", ScrollView { Lazy(kind: kind) { ZeroRow(row: endRow, zero: zero) } })
        only.end()
    }
}

@MainActor func outOfSightCases(_ kind: Kind) {
    // The container is from 1000 to 1000 + 40 * lines, with 1000 points after it.
    for lines in [1, 2, 3, 60] {
        let run = Case("below.\(lines)lines.\(kind.rawValue)", ScrollView {
            VStack(spacing: 0) {
                Color.blue.frame(width: 100, height: 1000)
                Lazy(kind: kind) { ForEach(0 ..< lines * kind.columns, id: \.self) { Row(row: $0) } }
                Color.blue.frame(width: 100, height: 1000)
            }
        })
        let end = 1000 + 40 * lines
        for y in [300, 599, 600, 601, 639, 641, 800, 999, 1001, end - 1, end, end + 1, end + 600, end - 1, 800, 601, 600, 599, 0] {
            run.move(CGFloat(y))
        }
        run.move(CGFloat(end + 600))
        run.move(0)
        run.end()
    }
    let anchored = Case("anchorBottom.\(kind.rawValue)", ScrollView {
        Lazy(kind: kind) { ForEach(0 ..< 60 * kind.columns, id: \.self) { Row(row: $0) } }
    }.defaultScrollAnchor(.bottom))
    anchored.move(1000)
    anchored.move(0)
    anchored.end()
    let above = Case("anchorBottomPast.\(kind.rawValue)", ScrollView {
        VStack(spacing: 0) {
            Lazy(kind: kind) { ForEach(0 ..< 10 * kind.columns, id: \.self) { Row(row: $0) } }
            Color.blue.frame(width: 100, height: 1000)
        }
    }.defaultScrollAnchor(.bottom))
    above.move(0)
    above.end()
    for height in [400, 300] as [CGFloat] {
        let tall = Case("tall\(Int(height)).\(kind.rawValue)", ScrollView {
            Lazy(kind: kind) { ForEach(0 ..< 10 * kind.columns, id: \.self) { Row(row: $0, height: height) } }
        })
        for y in [1, 0] { tall.move(CGFloat(y)) }
        tall.end()
    }
}

/// An outer row: 20 points, then the inner container.
struct Outer<Inner: View>: View {
    let row: Int
    @ViewBuilder let inner: Inner
    var body: some View {
        VStack(spacing: 0) {
            Color.red.frame(width: 100, height: 20)
            inner
        }
        .modifier(Noted(row: outerRow + row))
    }
}

func inner(_ outer: Int, _ row: Int) -> Int { innerRow + 100 * outer + row }

@MainActor func nestedCases(_ kind: Kind) {
    let count = 12 * kind.columns
    // Outer rows of 20 + 10 * 40 = 420 points.
    let down = [20, 50, 100, 200, 420, 440, 480, 2000, 480, 440, 420, 200, 100, 50, 0, 4000, 0]
    let stack = Case("nested.LazyVStack.\(kind.rawValue)", ScrollView {
        Lazy(kind: kind) {
            ForEach(0 ..< count, id: \.self) { outer in
                Outer(row: outer) { LazyVStack(spacing: 0) { ForEach(0 ..< 10, id: \.self) { Row(row: inner(outer, $0)) } } }
            }
        }
    })
    for y in down { stack.move(CGFloat(y)) }
    stack.end()
    // Outer rows of 20 + 80 = 100 points; cells of 20 by 80, 10 of them, without a scroll view of their own.
    let line = Case("nested.LazyHStack.\(kind.rawValue)", ScrollView {
        Lazy(kind: kind) {
            ForEach(0 ..< 3 * count, id: \.self) { outer in
                Outer(row: outer) { LazyHStack(spacing: 0) { ForEach(0 ..< 4, id: \.self) { Row(row: inner(outer, $0), width: 20, height: 80) } } }
            }
        }
    })
    for y in [10, 30, 100, 110, 130, 2000, 130, 100, 10, 0] { line.move(CGFloat(y)) }
    line.end()
    // The same with a scroll view for each outer row, 30 cells of 40 points.
    let scrolled = Case("nested.scrolledLazyHStack.\(kind.rawValue)", ScrollView {
        Lazy(kind: kind) {
            ForEach(0 ..< 3 * count, id: \.self) { outer in
                Outer(row: outer) {
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 0) { ForEach(0 ..< 30, id: \.self) { Row(row: inner(outer, $0), height: 80) } }
                    }
                    .frame(height: 80)
                }
            }
        }
    })
    for x in [20, 50, 200, 50, 200] { scrolled.moveInner(CGFloat(x)) }
    for y in [10, 30, 100, 110, 2000] { scrolled.move(CGFloat(y)) }
    for y in [110, 30, 0] { scrolled.move(CGFloat(y)) }
    scrolled.innerOffsets()
    scrolled.moveInner(0)
    scrolled.end()
}

/// A row without height after the last row, at the real end of the content, and jumps away from a container in sight.
@MainActor func moreCases(_ kind: Kind) {
    for zero in [Zero.clear0, .clear1] {
        // 10 lines fill the visible area exactly, 9 do not, 11 and 60 scroll.
        for lines in [9, 10, 11, 60] {
            let run = Case("end.\(zero.rawValue).\(lines)lines.\(kind.rawValue)", ScrollView {
                Lazy(kind: kind) {
                    ForEach(0 ..< lines * kind.columns, id: \.self) { Row(row: $0) }
                    ZeroRow(row: endRow, zero: zero)
                }
            })
            if lines > 10 {
                // Guessed heights change on the way, so the end is asked for again.
                func toEnd(minus distance: CGFloat = 0) { run.move(run.documentHeight - 400 - distance) }
                toEnd(minus: 30); toEnd(minus: 1); toEnd(); toEnd(); toEnd(minus: 1); toEnd(); toEnd(minus: 30); toEnd()
                run.move(0); toEnd(); toEnd(); run.move(0)
            }
            run.end()
        }
    }
    // The container is from 1000 to 1000 + 40 * lines.
    for lines in [1, 2, 3, 60] {
        let run = Case("jump.\(lines)lines.\(kind.rawValue)", ScrollView {
            VStack(spacing: 0) {
                Color.blue.frame(width: 100, height: 1000)
                Lazy(kind: kind) { ForEach(0 ..< lines * kind.columns, id: \.self) { Row(row: $0) } }
                Color.blue.frame(width: 100, height: 1000)
            }
        })
        let far = 1000 + 40 * lines + 600
        for y in [800, far, 800, 0, 800, 500, 800] { run.move(CGFloat(y)) }
        run.end()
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
    for kind in Kind.allCases {
        if CommandLine.arguments.contains("more") {
            moreCases(kind)
        } else {
            zeroCases(kind)
            outOfSightCases(kind)
            nestedCases(kind)
        }
    }
    print("done")
    exit(0)
}
