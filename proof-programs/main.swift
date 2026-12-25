// Does a rule still hear of an input it no longer reads? Public SwiftUI only. The child reads the size through its parent's proxy while the
// switch is on; the parent itself never does.
import AppKit
import SwiftUI

final class Switch: ObservableObject { @Published var on = true; @Published var tick = 0 }
var ownerRuns = 0, childRuns = 0
struct Child: View {
    let proxy: GeometryProxy
    @ObservedObject var s: Switch
    var body: some View {
        childRuns += 1
        if s.on { _ = proxy.size.width }
        return Color.clear
    }
}
struct Root: View {
    let s: Switch
    var body: some View {
        GeometryReader { proxy in
            let _ = ownerRuns += 1
            Child(proxy: proxy, s: s)
        }
    }
}
@MainActor func run() {
    _ = NSApplication.shared
    print("macOS \(ProcessInfo.processInfo.operatingSystemVersionString)")
    for start in [true, false] {
        ownerRuns = 0; childRuns = 0
        let s = Switch(); s.on = start
        let host = NSHostingView(rootView: Root(s: s))
        func show(_ what: String, _ width: Double) {
            host.frame = NSRect(x: 0, y: 0, width: width, height: 50)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.1))
            host.layoutSubtreeIfNeeded()
            print("SKIP start=\(start) \(what) width=\(Int(width)) ownerRuns=\(ownerRuns) childRuns=\(childRuns)")
        }
        show("first", 100); show("resize", 200); show("resize", 300)
        s.on = false; show("switch off", 300)
        show("resize 1 after off", 150); show("resize 2 after off", 250); show("resize 3 after off", 350)
        s.on = true; show("switch on", 350)
        show("resize 1 after on", 150); show("resize 2 after on", 250)
    }
}
MainActor.assumeIsolated { run() }
