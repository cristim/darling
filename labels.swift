import AppKit
import SwiftUI
// Which parts of a Label show inside a toolbar, compared by width with explicit label styles; public API only.
@available(macOS 14.0, *)
struct Row: View {
    var name: String
    var kind: Int
    @State var on = true
    @State var pick = 1
    var label: some View { Label("A rather long title", systemImage: "square.grid.2x2") }
    @ViewBuilder var body: some View {
        switch kind {
        case 0: label
        case 1: Button {} label: { label }
        case 2: Toggle(isOn: $on) { label }
        case 3: Picker("P", selection: $pick) { label.tag(1); label.tag(2) }.pickerStyle(.segmented)
        case 4: Menu { Button("x") {} } label: { label }
        case 5: HStack { label }
        case 6: Picker("P", selection: $pick) { label.tag(1); label.tag(2) }.pickerStyle(.menu)
        case 7: ControlGroup { Button {} label: { label }; Button {} label: { label } }
        case 8: Text("A rather long title")
        default: Toggle("A rather long title", isOn: $on)
        }
    }
}
let kinds = ["label", "button", "toggle", "segmented", "menu", "hstack", "menupicker", "controlgroup", "text", "texttoggle"]
@available(macOS 14.0, *) @MainActor func styled(_ v: some View, _ style: Int) -> AnyView {
    switch style {
    case 1: return AnyView(v.labelStyle(.iconOnly))
    case 2: return AnyView(v.labelStyle(.titleAndIcon))
    case 3: return AnyView(v.labelStyle(.titleOnly))
    default: return AnyView(v)
    }
}
@available(macOS 14.0, *) struct Root: View {
    var view: AnyView
    var body: some View { Color.clear.frame(width: 900, height: 200).toolbar { ToolbarItem(id: "it", placement: .automatic) { view } } }
}
@MainActor func widest(_ v: NSView) -> [String] {
    (v is NSSegmentedControl || v is NSButton ? ["\(type(of: v)) \(v.frame.width) title '\((v as? NSButton)?.title ?? "")' seg \((v as? NSSegmentedControl).map { s in (0 ..< s.segmentCount).map { "\(s.label(forSegment: $0) ?? "nil")/\(s.image(forSegment: $0) != nil)" } } ?? [])"] : []) + v.subviews.flatMap(widest)
}
@main struct Main {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.regular)
        guard #available(macOS 14.0, *) else { return }
        for (k, name) in kinds.enumerated() {
            for (s, style) in ["default", "iconOnly", "titleAndIcon", "titleOnly"].enumerated() {
                let host = NSHostingView(rootView: Root(view: styled(Row(name: name, kind: k), s)))
                host.sceneBridgingOptions = [.toolbars]
                let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 300), styleMask: [.titled, .resizable], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.orderFront(nil)
                RunLoop.main.run(until: Date().addingTimeInterval(0.25))
                let views = (window.toolbar?.items ?? []).compactMap(\.view)
                let outside = NSHostingView(rootView: styled(Row(name: name, kind: k), s)).fittingSize
                print("bar", name, style, "items", window.toolbar?.items.count ?? -1, "widths", views.map { "\($0.frame.width)x\($0.frame.height)" }, "outside", outside, s == 0 ? views.flatMap(widest) : [])
                window.orderOut(nil)
            }
        }
        print("done-labels")
    }
}
