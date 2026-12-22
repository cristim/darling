// GroupBox with the default style, custom and nested styles, and LabeledContent
// with a title. Needs a window server. Take a screenshot at "info: screenshot
// now": four boxes with a faint rounded platter, the first without a label, and
// one row with the title "Title" beside a small blue square.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_groupbox" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

/// Marks where a SwiftUI view is.
final class MarkerView: NSView {
    var name = ""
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

func square(_ name: String) -> some View {
    Color.blue.frame(width: 20, height: 20).background(Marker(name: name))
}

struct Tagged: GroupBoxStyle {
    let tag: String

    func makeBody(configuration: Configuration) -> some View {
        VStack {
            square(tag)
            GroupBox(configuration)
        }
    }
}

struct Root: View {
    let title = "Title"

    var body: some View {
        VStack(spacing: 12) {
            GroupBox { square("plain") }
                .background(Marker(name: "plainBox"))
            GroupBox(label: Text("Label").background(Marker(name: "label"))) { square("content") }
            GroupBox {
                GroupBox { square("inner") }
                    .groupBoxStyle(Tagged(tag: "innerStyle"))
            }
            .groupBoxStyle(Tagged(tag: "outerStyle"))
            GroupBox("Title only") { square("titled") }
            LabeledContent(title) { square("value") }
        }
        .padding()
    }
}

struct GroupBoxApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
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
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        let found = markers(in: content)
        func frames(_ name: String) -> [NSRect] {
            found.filter { $0.name == name }.map { $0.convert($0.bounds, to: nil) }
        }
        for name in ["plain", "label", "content", "inner", "innerStyle", "outerStyle", "titled", "value"] {
            check(frames(name).count == 1, "\(name) is shown once (\(frames(name).count))")
        }
        if let box = frames("plainBox").first, let plain = frames("plain").first {
            check(abs(box.width - plain.width - 10) < 1 && abs(box.height - plain.height - 10) < 1,
                  "an unlabeled box insets its content by 5 points (\(box.size))")
        } else {
            check(false, "the unlabeled box was found")
        }
        if let label = frames("label").first, let inside = frames("content").first {
            check(label.minY >= inside.maxY, "the label is above the content")
        }
        print("info: screenshot now")
        after(5) { finish() }
    }
}

GroupBoxApp.main()
