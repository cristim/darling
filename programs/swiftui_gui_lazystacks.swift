// LazyVStack and LazyHStack in one window. Needs a window server. Take a
// screenshot at "info: screenshot now": two identical columns (lazy, eager
// with a filling frame), two identical rows and a scrolling list of numbered rows.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_lazystacks" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var appearedRows: Set<Int> = []

// The row count is the only argument, 200 without one.
let rowCount = CommandLine.arguments.count > 1 ? Int(CommandLine.arguments[1]) ?? 200 : 200
var rowBuilds = 0
var rowAppears = 0
let started = Date()

// Prints the counts while the main thread is busy: growing without end means rows are made again.
func report() {
    print("info: t=\(Int(Date().timeIntervalSince(started))) rows=\(rowCount) built=\(rowBuilds) appeared=\(rowAppears)")
}

func reportEvery(_ seconds: Double) {
    DispatchQueue.global().asyncAfter(deadline: .now() + seconds) {
        report()
        reportEvery(seconds)
    }
}

final class MarkerView: NSView {
    var name = ""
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

struct Pair: View {
    let prefix: String

    var body: some View {
        Marker(name: prefix + "a").frame(width: 30, height: 10).background(Color.red)
        Marker(name: prefix + "b").frame(width: 50, height: 20).background(Color.blue)
    }
}

struct Root: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 20) {
                LazyVStack(alignment: .leading, spacing: 7) { Pair(prefix: "lv-") }
                    .background(Marker(name: "lv-stack"))
                    .frame(width: 200)
                VStack(alignment: .leading, spacing: 7) { Pair(prefix: "v-") }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Marker(name: "v-stack"))
                    .frame(width: 200)
            }
            HStack(spacing: 20) {
                LazyHStack(alignment: .bottom, spacing: 7) { Pair(prefix: "lh-") }
                    .background(Marker(name: "lh-stack"))
                HStack(alignment: .bottom, spacing: 7) { Pair(prefix: "h-") }
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .background(Marker(name: "h-stack"))
            }
            .frame(height: 60)
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: .sectionHeaders) {
                    ForEach(0 ..< rowCount, id: \.self) { row in
                        let _ = (rowBuilds += 1)
                        Text("Row \(row)")
                            .frame(width: 180, height: 20)
                            .onAppear { rowAppears += 1; appearedRows.insert(row) }
                    }
                }
                .background(Marker(name: "scroll-stack"))
            }
            .frame(width: 200, height: 100)
        }
        .padding()
    }
}

struct LazyStacksApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func views<T: NSView>(of type: T.Type, in view: NSView) -> [T] {
    ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { views(of: type, in: $0) }
}

/// The frames of the two children relative to their stack, and the size of the stack.
func layout(_ prefix: String, in content: NSView) -> [CGRect]? {
    let markers = views(of: MarkerView.self, in: content)
    func frame(_ name: String) -> CGRect? {
        markers.first { $0.name == prefix + name }.map { $0.convert($0.bounds, to: content) }
    }
    guard let stack = frame("stack"), let a = frame("a"), let b = frame("b") else { return nil }
    return [
        a.offsetBy(dx: -stack.minX, dy: -stack.minY),
        b.offsetBy(dx: -stack.minX, dy: -stack.minY),
        CGRect(origin: .zero, size: stack.size),
    ]
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

reportEvery(5)

after(5) {
    report()
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    let lazyColumn = layout("lv-", in: content)
    check(lazyColumn != nil && lazyColumn == layout("v-", in: content), "LazyVStack lays out as VStack")
    check(lazyColumn?.last?.size == CGSize(width: 200, height: 37), "the column is 200 by 37")
    let lazyRow = layout("lh-", in: content)
    check(lazyRow != nil && lazyRow == layout("h-", in: content), "LazyHStack lays out as HStack")
    check(lazyRow?.last?.size == CGSize(width: 87, height: 60), "the row is 87 by 60")
    check(appearedRows.count == rowCount, "all 200 rows appeared (\(appearedRows.count))")
    let scroll = views(of: NSScrollView.self, in: content).first
    let stackWidth = views(of: MarkerView.self, in: content).first { $0.name == "scroll-stack" }?.frame.width
    let clipWidth = scroll?.contentView.bounds.width
    check(stackWidth != nil && stackWidth == clipWidth, "the scrolled stack is as wide as the viewport")
    let height = scroll?.contentView.subviews.first?.frame.height
    check(height == CGFloat(rowCount * 20), "the scrolled document is 4000 high (\(height.map { "\($0)" } ?? "none"))")
    print("info: screenshot now")
    after(5) { finish() }
}

LazyStacksApp.main()
