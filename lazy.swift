import AppKit
import SwiftUI
@MainActor func size<V: View>(_ name: String, _ v: V) { let h = NSHostingView(rootView: v); h.layoutSubtreeIfNeeded(); print("SIZE \(name) \(h.fittingSize)") }
@MainActor func c(_ w: CGFloat, _ h: CGFloat) -> some View { Color.red.frame(width: w, height: h) }
@main struct Main { @MainActor static func main() {
    setvbuf(stdout, nil, _IOLBF, 0)
    size("LazyVStack 30x10 50x20", LazyVStack(spacing: 7) { c(30, 10); c(50, 20) }.fixedSize())
    size("LazyHStack 30x10 50x20", LazyHStack(spacing: 7) { c(30, 10); c(50, 20) }.fixedSize())
    size("LazyHStack 50x20 30x10", LazyHStack(spacing: 7) { c(50, 20); c(30, 10) }.fixedSize())
    size("LazyHStack bottom 30x10 50x20", LazyHStack(alignment: .bottom, spacing: 7) { c(30, 10); c(50, 20) }.fixedSize())
    size("LazyHStack 5 low then high", LazyHStack(spacing: 7) { ForEach(0..<5) { c(30, $0 == 0 ? 10 : 40) } }.fixedSize())
} }
