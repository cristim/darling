// The scroll edge effect and clip modifiers on a scroll view. Needs a window
// server. Take a screenshot at "info: screenshot now": a scroll view of
// numbered rows, scrolled down, with no edge effect and with its content
// clipped at its bounds (Darling records both modifiers and draws neither).
// The SPI scrollEdgeEffectDisabled has no public declaration, so it is not
// used here.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_scrolledge" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var appeared = false
var styled = false

struct Edges<Content: View>: View {
    let content: Content

    var body: some View {
        if #available(macOS 26.0, *) {
            content
                .scrollEdgeEffectStyle(.hard, for: .top)
                .scrollEdgeEffectStyle(.soft, for: .bottom)
                .scrollClipDisabled()
                .onAppear { styled = true }
        } else {
            content
        }
    }
}

struct Root: View {
    var body: some View {
        Edges(content: ScrollView {
            VStack(spacing: 0) {
                ForEach(0 ..< 40, id: \.self) { row in
                    Text("Row \(row)").frame(width: 180, height: 20)
                }
            }
        }
        .frame(width: 200, height: 100))
        .padding(40)
        .onAppear { appeared = true }
    }
}

struct ScrollEdgeApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func scrollView(in view: NSView) -> NSScrollView? {
    (view as? NSScrollView) ?? view.subviews.lazy.compactMap { scrollView(in: $0) }.first
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let scroll = scrollView(in: content)
    else {
        print("FAIL: no window or scroll view")
        exit(1)
    }
    check(appeared, "the body was evaluated")
    check(styled, "the modified scroll view appeared")
    scroll.contentView.scroll(to: NSPoint(x: 0, y: 110))
    scroll.reflectScrolledClipView(scroll.contentView)
    check(scroll.contentView.bounds.origin.y == 110, "the content scrolls (\(scroll.contentView.bounds.origin.y))")
    after(1) {
        print("info: screenshot now")
        after(5) { finish() }
    }
}

ScrollEdgeApp.main()
