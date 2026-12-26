import AppKit
import SwiftUI
// Which style a Toggle without a style gets in each container, compared with explicit styles; public API only.
@available(macOS 14.0, *) @MainActor func toggle(_ style: Int) -> AnyView {
    let t = Toggle(isOn: .constant(true)) { Color.red.frame(width: 60, height: 10) }
    switch style {
    case 1: return AnyView(t.toggleStyle(.checkbox))
    case 2: return AnyView(t.toggleStyle(.switch))
    case 3: return AnyView(t.toggleStyle(.button))
    case 4: return AnyView(t.toggleStyle(.automatic))
    default: return AnyView(t)
    }
}
@available(macOS 14.0, *) @MainActor func place(_ kind: String, _ t: AnyView) -> AnyView {
    switch kind {
    case "form": return AnyView(Form { t })
    case "columns": return AnyView(Form { t }.formStyle(.columns))
    case "grouped": return AnyView(Form { t }.formStyle(.grouped))
    case "groupedsection": return AnyView(Form { Section("S") { t } }.formStyle(.grouped))
    case "groupedhstack": return AnyView(Form { HStack { t } }.formStyle(.grouped))
    case "list": return AnyView(List { t })
    case "sidebar": return AnyView(List { t }.listStyle(.sidebar))
    case "groupbox": return AnyView(GroupBox("G") { t })
    case "controlgroup": return AnyView(ControlGroup { t })
    case "toolbar": return AnyView(Color.clear.toolbar { ToolbarItem(placement: .automatic) { t } })
    case "toolbarhstack": return AnyView(Color.clear.toolbar { ToolbarItem(placement: .automatic) { HStack { t } } })
    case "toolbargroupbox": return AnyView(Color.clear.toolbar { ToolbarItem(placement: .automatic) { GroupBox { t } } })
    default: return t
    }
}
@MainActor func controls(_ v: NSView) -> [String] {
    let own = v is NSSwitch ? ["switch \(v.frame.size)"] : (v as? NSButton).map { ["button bordered \($0.isBordered) \($0.frame.size)"] } ?? []
    return own + v.subviews.flatMap(controls)
}
@main struct Main {
    @MainActor static func main() {
        setvbuf(stdout, nil, _IONBF, 0)
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.regular)
        guard #available(macOS 14.0, *) else { return }
        for kind in ["plain", "form", "columns", "grouped", "groupedsection", "groupedhstack", "list", "sidebar", "groupbox", "controlgroup", "toolbar", "toolbarhstack", "toolbargroupbox"] {
            for (s, style) in ["default", "checkbox", "switch", "button", "automatic"].enumerated() {
                let host = NSHostingView(rootView: place(kind, toggle(s)))
                host.sceneBridgingOptions = [.toolbars]
                let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 200), styleMask: [.titled, .resizable], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.orderFront(nil)
                RunLoop.main.run(until: Date().addingTimeInterval(0.25))
                let bar = (window.toolbar?.items ?? []).compactMap(\.view)
                print("tog", kind, style, "fit", host.fittingSize, "controls", controls(host) + bar.flatMap(controls), "bar", bar.map { "\($0.frame.size)" })
                window.orderOut(nil)
            }
        }
        print("done-toggle")
    }
}
