import AppKit
import SwiftUI
let n = 268
final class Out { static var log = [String]() }
struct Cell: View {
    let i: Int; @State private var token = 0
    var body: some View { Color.red.frame(height: 40).onAppear { if i == 0 || i == 200 { token += 1; Out.log.append("cell \(i) appears, count \(token)") } } }
}
final class Model: ObservableObject { @Published var ids = Array(0..<n); @Published var target: Int?; @Published var anchor: UnitPoint? }
struct Reader: View {
    @ObservedObject var m: Model; let grid: Bool
    var body: some View { ScrollViewReader { p in ScrollView {
        if grid { LazyVGrid(columns: Array(repeating: GridItem(.fixed(100), spacing: 10), count: 3), spacing: 10) { ForEach(m.ids, id: \.self) { Cell(i: $0) } } }
        else { LazyVStack(spacing: 10) { ForEach(m.ids, id: \.self) { Cell(i: $0) } } } }
        .onReceive(m.$target) { t in if let t { p.scrollTo(t, anchor: m.anchor) } } } }
}
func find(_ v: NSView) -> NSScrollView? { if let s = v as? NSScrollView { return s }; for x in v.subviews { if let s = find(x) { return s } }; return nil }
@MainActor func spin(_ t: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: t)) }
@MainActor func show<V: View>(_ v: V) -> (NSWindow, NSView) {
    let w = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 400, height: 500), styleMask: [.titled], backing: .buffered, defer: false)
    let h = NSHostingView(rootView: v); w.contentView = h; w.orderFront(nil); spin(1.0); return (w, h) }
@MainActor func size<V: View>(_ name: String, _ v: V) { let h = NSHostingView(rootView: v.fixedSize()); h.layoutSubtreeIfNeeded(); print("SIZE \(name) \(h.fittingSize)") }
@MainActor func pos(_ what: String, _ h: NSView) { let s = find(h)!; print("\(what): offset \(s.contentView.bounds.minY) document \(s.documentView!.frame.size) \(Out.log)"); Out.log = [] }
@main struct Main { @MainActor static func main() {
    setvbuf(stdout, nil, _IOLBF, 0); NSApplication.shared.setActivationPolicy(.accessory)
    let c = Color.red.frame(width: 50, height: 20)
    size("VStack colors", VStack { c; c; c }); size("LazyVStack colors", LazyVStack { c; c; c }); size("LazyHStack colors", LazyHStack { c; c; c })
    size("VStack texts", VStack { Text("a"); Text("bbbb"); Text("c") }); size("LazyVStack texts", LazyVStack { Text("a"); Text("bbbb"); Text("c") }); size("one text", Text("a"))
    size("LazyVStack first narrow", LazyVStack { Color.red.frame(width: 30, height: 20); Color.red.frame(width: 90, height: 20) })
    size("LazyVGrid colors", LazyVGrid(columns: [GridItem(.fixed(50)), GridItem(.fixed(50))]) { c; c; c; c }); size("LazyHGrid colors", LazyHGrid(rows: [GridItem(.fixed(20)), GridItem(.fixed(20))]) { c; c; c; c })
    size("LazyVGrid flexible", LazyVGrid(columns: [GridItem(), GridItem()]) { c; Color.red.frame(width: 90, height: 20); c; c })
    size("LazyVStack empty", LazyVStack { EmptyView() }); size("LazyVGrid empty", LazyVGrid(columns: [GridItem(.fixed(50))]) { EmptyView() })
    size("LazyVStack section", LazyVStack(spacing: 5) { Section(header: c) { c; c } }); size("LazyVGrid section", LazyVGrid(columns: [GridItem(.fixed(50)), GridItem(.fixed(50))], spacing: 5) { Section(header: c) { c; c } })
    for grid in [false, true] { let m = Model(); let (w, h) = show(Reader(m: m, grid: grid)); let k = grid ? "grid" : "stack"
        pos("\(k) start", h); m.target = 200; spin(0.8); pos("\(k) scrollTo 200", h); m.anchor = .top; m.target = 100; spin(0.8); pos("\(k) scrollTo 100 top", h)
        m.target = 0; spin(0.8); pos("\(k) scrollTo 0 top", h); m.anchor = .center; m.target = 200; spin(0.8); pos("\(k) scrollTo 200 center", h)
        m.ids.removeFirst(30); spin(0.8); pos("\(k) first 30 removed", h); m.ids = Array(0..<5); spin(0.8); pos("\(k) only 5 left", h); w.orderOut(nil) }
} }
