// _controlSizingBehavior, symbolVariableValueMode and HelpButton in one window.
// Needs a window server. Take a screenshot at "info: screenshot now": two equal
// buttons, a star symbol and a round help button. Pressing the help button only
// logs on Darling, whose NSHelpManager does not open help.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var symbolModeIsDraw = false

/// Marks where a SwiftUI view is, without taking its clicks.
final class MarkerView: NSView {
    var name = ""
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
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

struct ModeReader: View {
    @Environment(\.symbolVariableValueMode) private var mode

    var body: some View {
        Image(systemName: "star")
            .onAppear { symbolModeIsDraw = mode == .draw }
    }
}

struct Root: View {
    var body: some View {
        VStack(spacing: 12) {
            Button("Same size") {}
                .background(Marker(name: "without"))
            Button("Same size") {}
                ._controlSizingBehavior(.flexible)
                .background(Marker(name: "with"))
            ModeReader()
                .environment(\.symbolVariableValueMode, .draw)
            HelpButton(anchor: "anchor", book: "book")
        }
        .padding()
    }
}

struct SmallRestApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}


func buttons(in view: NSView) -> [NSButton] {
    ((view as? NSButton).map { [$0] } ?? []) + view.subviews.flatMap { buttons(in: $0) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    let marked = markers(in: content)
    let without = marked.first(where: { $0.name == "without" })?.bounds.size
    let with = marked.first(where: { $0.name == "with" })?.bounds.size
    check(without != nil && without!.width > 0 && with == without, "the sizing behavior leaves the size unchanged")
    check(symbolModeIsDraw, "a child reads the symbol variable value mode")
    // Bordered buttons in a control group put transparent NSButtons over their labels, others create none; the help button is the opaque one.
    let help = buttons(in: content).filter { !$0.isTransparent }
    check(help.count == 1 && help[0].frame.width > 0, "there is one help button")
    print("info: screenshot now")
    after(5) {
        help.first?.performClick(nil)
        after(1) {
            check(true, "still running after pressing the help button")
            print(failures == 0 ? "PASS: swiftui_gui_small_rest" : "FAIL: \(failures) check(s)")
            exit(failures == 0 ? 0 : 1)
        }
    }
}

SmallRestApp.main()
