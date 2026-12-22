// A text with a TextRenderer beside the same text without one. TextRenderer is
// not implemented yet, so both must be drawn and the renderer's draw must
// not run. Needs a window server. Take a screenshot at "info: screenshot now":
// "Ag" twice, one above the other. The framework's one log line about
// textRenderer is not checked here.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_text_renderer" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var draws = 0

struct Slanted: TextRenderer {
    func draw(layout: Text.Layout, in ctx: inout GraphicsContext) {
        draws += 1
    }
}

/// Marks where a SwiftUI view is, without drawing anything.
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

struct Root: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Ag")
                .font(.system(size: 40))
                .frame(width: 120, height: 60)
                .background(Marker(name: "plain"))
            Text("Ag")
                .font(.system(size: 40))
                .textRenderer(Slanted())
                .frame(width: 120, height: 60)
                .background(Marker(name: "rendered"))
        }
        .padding()
    }
}

struct TextRendererApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func markers(in view: NSView) -> [MarkerView] {
    ((view as? MarkerView).map { [$0] } ?? []) + view.subviews.flatMap { markers(in: $0) }
}

/// The number of pixels in the marked area that differ from its corner.
func inked(_ name: String, in content: NSView) -> Int {
    guard let marker = markers(in: content).first(where: { $0.name == name }) else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let area = marker.convert(marker.bounds, to: content)
    guard let bitmap = content.bitmapImageRepForCachingDisplay(in: area) else {
        print("FAIL: no bitmap")
        exit(1)
    }
    content.cacheDisplay(in: area, to: bitmap)
    func pixel(_ x: Int, _ y: Int) -> [CGFloat] {
        guard let color = bitmap.colorAt(x: x, y: y) else { return [] }
        return [color.redComponent, color.greenComponent, color.blueComponent, color.alphaComponent]
    }
    let corner = pixel(0, 0)
    var count = 0
    for y in 0 ..< Int(bitmap.pixelsHigh) {
        for x in 0 ..< Int(bitmap.pixelsWide) where pixel(x, y) != corner {
            count += 1
        }
    }
    return count
}

// The layers under a view: text is drawn into a layer, which cacheDisplay does not read.
func describeLayers(_ layer: NSObject, depth: Int) {
    let bounds = layer.value(forKey: "bounds")
    let contents = layer.value(forKey: "contents") != nil
    let hidden = layer.value(forKey: "hidden")
    print("info: layer \(depth) \(type(of: layer)) bounds=\(String(describing: bounds)) "
        + "contents=\(contents) hidden=\(String(describing: hidden))")
    for child in layer.value(forKey: "sublayers") as? [NSObject] ?? [] {
        describeLayers(child, depth: depth + 1)
    }
}

func describeViews(_ view: NSView, depth: Int) {
    print("info: view \(depth) \(type(of: view)) frame=\(view.frame)")
    if let layer = view.value(forKey: "layer") as? NSObject {
        describeLayers(layer, depth: 0)
    }
    view.subviews.forEach { describeViews($0, depth: depth + 1) }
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
    describeViews(content, depth: 0)
    let plain = inked("plain", in: content)
    let rendered = inked("rendered", in: content)
    print("info: inked pixels plain=\(plain) rendered=\(rendered)")
    check(plain > 0, "the plain text is drawn")
    check(rendered > 0, "the text with a renderer is drawn")
    check(draws == 0, "the renderer's draw did not run")
    print("info: screenshot now")
    after(5) { finish() }
}

TextRendererApp.main()
