import AppKit
import SwiftUI
// The baselines a container reports from its children; public API only.
func show(_ name: String, _ view: some View) {
    let host = NSHostingView(rootView: ZStack(alignment: .topLeading) {
        view.alignmentGuide(.top) { d in
            print("guide", name, "height", d.height, "first", d[.firstTextBaseline], "last", d[.lastTextBaseline],
                  "explicit", d[explicit: .firstTextBaseline] as Any, d[explicit: .lastTextBaseline] as Any)
            return 0
        }
    }.frame(width: 300, height: 300))
    host.frame = NSRect(x: 0, y: 0, width: 300, height: 300)
    host.layoutSubtreeIfNeeded()
}
@main struct Main {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        _ = NSApplication.shared
        let f = Font.custom("Helvetica", size: 20)
        show("text", Text("Aa").font(f))
        show("two-lines", Text("Aa\nBb").font(f))
        show("padded", Text("Aa").font(f).padding(10))
        show("vstack", VStack(spacing: 0) { Text("Aa").font(f); Text("Bb").font(f); Text("Cc").font(f) })
        show("hstack", HStack(alignment: .top, spacing: 0) { Text("Aa").font(f); Text("Bb").font(.custom("Helvetica", size: 40)) })
        show("hstack-tall-first", HStack(alignment: .top, spacing: 0) { Text("Bb").font(.custom("Helvetica", size: 40)); Text("Aa").font(f) })
        show("color", Color.red.frame(width: 10, height: 30))
        show("vstack-color-last", VStack(spacing: 0) { Text("Aa").font(f); Color.red.frame(width: 10, height: 30) })
        show("frame", Text("Aa").font(f).frame(width: 100, height: 100))
        print("done-guides")
    }
}
