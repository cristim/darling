// Which cells the lazy containers of SwiftUI create, show and drop, by public API only.
import AppKit
import SwiftUI

final class Log { static var made = Set<Int>(), shown = Set<Int>(), gone = Set<Int>(), bodies = 0, inits = 0, events = [String]()
    static func reset() { made = []; shown = []; gone = []; bodies = 0; inits = 0 } }
func ranges(_ s: Set<Int>) -> String {
    var out = [String](), a: Int?, b = 0
    for i in s.sorted() { if let x = a, i == b + 1 { b = i; _ = x } else { if let x = a { out.append(x == b ? "\(x)" : "\(x)-\(b)") }; a = i; b = i } }
    if let x = a { out.append(x == b ? "\(x)" : "\(x)-\(b)") }
    return "\(s.count)[" + out.joined(separator: ",") + "]"
}
struct Cell: View {
    let i: Int, h: CGFloat, w: CGFloat?
    @State private var token = Int.random(in: 1000...9999)
    init(i: Int, h: CGFloat, w: CGFloat? = nil) { self.i = i; self.h = h; self.w = w; Log.inits += 1 }
    var body: some View {
        Log.made.insert(i); Log.bodies += 1
        if i == 0 { Log.events.append("token0=\(token)") }
        return Color.red.frame(width: w, height: h).onAppear { Log.shown.insert(i) }.onDisappear { Log.gone.insert(i) }
    }
}
let n = 268
func fixed(_ c: Int) -> [GridItem] { Array(repeating: GridItem(.fixed(100), spacing: 10), count: c) }
@MainActor func content(_ kind: String) -> AnyView {
    switch kind {
    case "vgrid": return AnyView(ScrollView { LazyVGrid(columns: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } } })
    case "adaptive": return AnyView(ScrollView { LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 10)], spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } } })
    case "varied": return AnyView(ScrollView { LazyVGrid(columns: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: $0 < 60 ? 40 : 120) } } })
    case "hgrid": return AnyView(ScrollView(.horizontal) { LazyHGrid(rows: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 100, w: 40) } } })
    case "vstack": return AnyView(ScrollView { LazyVStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } } })
    case "vstackvaried": return AnyView(ScrollView { LazyVStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: $0 < 20 ? 40 : 120) } } })
    case "hstack": return AnyView(ScrollView(.horizontal) { LazyHStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 100, w: 40) } } })
    case "header": return AnyView(ScrollView { VStack(spacing: 0) { Color.blue.frame(height: 300); LazyVGrid(columns: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } }; Color.blue.frame(height: 50) } })
    case "below": return AnyView(ScrollView { VStack(spacing: 0) { Color.blue.frame(height: 3000); LazyVGrid(columns: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } } } })
    case "noscroll": return AnyView(LazyVGrid(columns: fixed(3), spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } }.frame(height: 500, alignment: .top))
    case "noscrollstack": return AnyView(LazyVStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } }.frame(height: 500, alignment: .top))
    case "narrow": return AnyView(ScrollView { LazyVStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40, w: $0 < 30 ? 50 : 300) } }.border(.green) })
    default: return AnyView(ScrollView { VStack(spacing: 10) { ForEach(0..<n, id: \.self) { Cell(i: $0, h: 40) } } })
    }
}
func find(_ v: NSView) -> NSScrollView? { if let s = v as? NSScrollView { return s }; for x in v.subviews { if let s = find(x) { return s } }; return nil }
@MainActor func spin(_ t: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: t)) }
@main struct Main { @MainActor static func main() {
    setvbuf(stdout, nil, _IOLBF, 0)
    let kind = CommandLine.arguments[1]; NSApplication.shared.setActivationPolicy(.accessory)
    let w = NSWindow(contentRect: NSRect(x: 50, y: 50, width: 400, height: 500), styleMask: [.titled], backing: .buffered, defer: false)
    let host = NSHostingView(rootView: content(kind)); w.contentView = host; w.orderFront(nil); spin(1.5)
    func report(_ what: String) { let s = find(host); let d = s?.documentView?.frame.size ?? .zero
        print("\(kind) \(what): made \(ranges(Log.made)) bodies \(Log.bodies) inits \(Log.inits) appeared \(ranges(Log.shown)) disappeared \(ranges(Log.gone)) document \(Int(d.width))x\(Int(d.height)) offset \(s.map { "\(Int($0.contentView.bounds.minX)),\(Int($0.contentView.bounds.minY))" } ?? "-") \(Log.events)"); Log.events = []; Log.reset() }
    report("start")
    guard let s = find(host) else { return }
    let horizontal = kind.hasPrefix("h") && kind != "header"
    func scroll(_ to: CGFloat, _ name: String) { s.contentView.scroll(to: horizontal ? NSPoint(x: to, y: 0) : NSPoint(x: 0, y: to)); s.reflectScrolledClipView(s.contentView); spin(0.6); report(name) }
    scroll(20, "to 20"); scroll(60, "to 60"); scroll(400, "to 400"); scroll(2000, "to 2000")
    let d = s.documentView!.frame.size; scroll((horizontal ? d.width - 400 : d.height - 500), "to end"); scroll(0, "to 0")
    w.setContentSize(NSSize(width: 400, height: 800)); spin(0.6); report("taller")
} }
