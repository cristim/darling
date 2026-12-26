import AppKit
import SwiftUI
@MainActor func size<V: View>(_ name: String, _ v: V) { let h = NSHostingView(rootView: v); h.layoutSubtreeIfNeeded(); print("SIZE \(name) \(h.fittingSize)") }
@MainActor var c: some View { Color.red.frame(width: 50, height: 20) }
@MainActor var t: some View { Text("a").fixedSize() }
@main struct Main { @MainActor static func main() {
    setvbuf(stdout, nil, _IOLBF, 0)
    let one = [GridItem(.fixed(50))], two = [GridItem(.fixed(50)), GridItem(.fixed(50))]
    size("text", t); size("VStack t t", VStack { t; t }); size("LazyVStack t t", LazyVStack { t; t }.fixedSize()); size("VStack t c", VStack { t; c }); size("LazyVStack t c t", LazyVStack { t; c; t }.fixedSize()); size("VStack t c t", VStack { t; c; t })
    size("LazyVGrid1 t t", LazyVGrid(columns: one) { t; t }); size("LazyVGrid1 t c t", LazyVGrid(columns: one) { t; c; t }); size("LazyVGrid2 t t t t", LazyVGrid(columns: two) { t; t; t; t }); size("LazyVGrid2 t c t t", LazyVGrid(columns: two) { t; c; t; t })
    let rows = [GridItem(.fixed(20)), GridItem(.fixed(20))]
    size("HStack t t", HStack { t; t }); size("LazyHStack t t", LazyHStack { t; t }.fixedSize()); size("LazyHGrid1 t t", LazyHGrid(rows: [GridItem(.fixed(20))]) { t; t }); size("LazyHGrid2 t t t t", LazyHGrid(rows: rows) { t; t; t; t }); size("LazyHGrid2 c c c c", LazyHGrid(rows: rows) { c; c; c; c })
    size("LazyVGrid flexible first line", LazyVGrid(columns: [GridItem(), GridItem()]) { c; c; Color.red.frame(width: 90, height: 20); c }.fixedSize())
    size("LazyVStack 5 narrow then wide", LazyVStack { ForEach(0..<5) { Color.red.frame(width: $0 == 0 ? 30 : 90, height: 20) } }.fixedSize())
    size("LazyVStack two ForEach same ids", LazyVStack(spacing: 0) { ForEach(0..<5) { _ in c }; ForEach(0..<5) { _ in c } })
} }
