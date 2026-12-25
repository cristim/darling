// Does a view that reads a value through its parent's GeometryProxy depend on that value itself? Public SwiftUI only.
import AppKit
import SwiftUI

final class Log { var owner = 0, body: [String: Int] = [:], seen: [String: CGFloat] = [:] }
let log = Log()
func note(_ name: String, _ width: CGFloat?) -> Color {
    log.body[name, default: 0] += 1
    if let width { log.seen[name] = width }
    return Color.clear
}

struct Reader: View { let proxy: GeometryProxy; var body: some View { note("reader", proxy.size.width) } }
struct Holder: View { let proxy: GeometryProxy; var body: some View { note("holder", nil) } }
// Always equal: the parent gives no reason to run it again.
struct EqualReader: View, Equatable {
    let proxy: GeometryProxy
    static func == (a: Self, b: Self) -> Bool { true }
    var body: some View { note("equalReader", proxy.size.width) }
}
struct EqualHolder: View, Equatable {
    let proxy: GeometryProxy
    static func == (a: Self, b: Self) -> Bool { true }
    var body: some View { note("equalHolder", nil) }
}
// The control: always equal, and handed the width itself. It must go stale if == is honoured.
struct EqualWidth: View, Equatable {
    let width: CGFloat
    static func == (a: Self, b: Self) -> Bool { true }
    var body: some View { note("equalWidth", width) }
}
// Reads the size only while a switch of its own is on, and not in its latest run after that.
struct Root: View {
    let which: String
    var body: some View {
        GeometryReader { proxy in
            let _ = log.owner += 1
            let _ = which == "ownerReads" ? { log.seen["owner"] = proxy.size.width }() : ()
            switch which {
            case "reader": Reader(proxy: proxy)
            case "holder": Holder(proxy: proxy)
            case "equalReader": EqualReader(proxy: proxy).equatable()
            case "equalReaderPlain": EqualReader(proxy: proxy)
            case "equalHolder": EqualHolder(proxy: proxy).equatable()
            case "equalWidth": EqualWidth(width: proxy.size.width).equatable()
            default: EqualReader(proxy: proxy).equatable()
            }
        }
    }
}

@MainActor func run() {
    _ = NSApplication.shared
    print("macOS \(ProcessInfo.processInfo.operatingSystemVersionString)")
    for which in ["reader", "holder", "equalReader", "equalReaderPlain", "equalHolder", "equalWidth", "ownerReads"] {
        log.owner = 0; log.body = [:]; log.seen = [:]
        let host = NSHostingView(rootView: Root(which: which))
        for width in [100.0, 200, 200, 300, 150] {
            host.frame = NSRect(x: 0, y: 0, width: width, height: 50)
            host.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            print("LEND \(which) width=\(Int(width)) ownerRuns=\(log.owner) bodyRuns=\(log.body.values.first ?? 0) childSaw=\(log.body.keys.first.flatMap { log.seen[$0] }.map { "\(Int($0))" } ?? "-")")
        }
    }
}
MainActor.assumeIsolated { run() }
