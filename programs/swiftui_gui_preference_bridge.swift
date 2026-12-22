// Preferences and layout across the hosting view nested in a ScrollView. Needs a window server.
// PREFBRIDGE-MARK-7e4a
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

struct NameKey: PreferenceKey {
    static var defaultValue: String { "" }
    static func reduce(value: inout String, nextValue: () -> String) {
        value += nextValue()
    }
}

var seen: [String] = []
var changeChild: (() -> Void)?

// Only this view's own state changes; nothing outside the ScrollView is re-evaluated.
struct ChildRow: View {
    @State private var name = "initial"

    var body: some View {
        let _ = print("info: ChildRow.body name=\(name)")
        Text("PREFBRIDGE-MARK-7e4a")
            .preference(key: NameKey.self, value: name)
            .onAppear { changeChild = { name = "changed" } }
    }
}

struct Root: View {
    var body: some View {
        VStack {
            ScrollView { ChildRow() }
                .frame(width: 200, height: 60)
                .onPreferenceChange(NameKey.self) { seen.append($0) }
            Color.clear
                .frame(width: 100, height: 100)
                .background(
                    ScrollView {
                        Color.red.frame(width: 20, height: 80)
                        Color.blue.frame(width: 20, height: 80)
                    }
                )
        }
    }
}

struct BridgeApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func scrollViews(in view: NSView) -> [NSScrollView] {
    ((view as? NSScrollView).map { [$0] } ?? []) + view.subviews.flatMap { scrollViews(in: $0) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

func poll(until deadline: DispatchTime, _ condition: @escaping () -> Bool, then: @escaping () -> Void) {
    if condition() || DispatchTime.now() >= deadline {
        then()
    } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            poll(until: deadline, condition, then: then)
        }
    }
}

func documentHeights() -> [CGFloat] {
    let content = NSApp.windows.first(where: \.isVisible)?.contentView
    return content.map { scrollViews(in: $0) }?
        .compactMap { $0.contentView.subviews.first?.frame.height } ?? []
}

func finish() {
    let heights = documentHeights()
    print("info: preference values \(seen)")
    print("info: document heights \(heights.map { Int($0) })")
    check(heights.count == 2, "two scroll views exist")
    check(heights.contains { $0 >= 160 }, "the two rows in the background are stacked, not overlapped")
    print(failures == 0 ? "PASS: swiftui_gui_preference_bridge" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

DispatchQueue.main.async {
    poll(until: .now() + 10, {
        seen.last == "initial" && changeChild != nil && documentHeights().contains { $0 >= 160 }
    }) {
        check(seen.last == "initial", "the outer host saw the nested value")
        print("info: changing the state of ChildRow")
        changeChild?()
        poll(until: .now() + 10, { seen.last == "changed" }) {
            check(seen.last == "changed", "a state change inside the ScrollView reached the outer host")
            finish()
        }
    }
}

BridgeApp.main()
