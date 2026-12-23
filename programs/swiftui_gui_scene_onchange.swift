// Regression test for Scene.onChange(of:...) inside AppGraph (PR #143).
// Before the fix, CycleDetector read ViewGraph.current while AppGraph was
// current, aborting before creating any window.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var trigger: (() -> Void)?
var twoArgEvents: [(Int, Int)] = []
var oneArgEvents: [Int] = []

struct SceneOnChangeApp: App {
    @State private var count = 0

    var body: some Scene {
        WindowGroup {
            Color.blue
                .frame(width: 300, height: 200)
                .onAppear {
                    trigger = { count += 1 }
                }
        }
        .onChange(of: count, initial: true) { old, new in
            twoArgEvents.append((old, new))
        }
        .onChange(of: count) { new in
            oneArgEvents.append(new)
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
    print("info: triggering count change")
    trigger?()
}

DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
    let visible = NSApp.windows.filter(\.isVisible).count
    print("info: visible=\(visible) twoArg=\(twoArgEvents) oneArg=\(oneArgEvents)")
    check(visible == 1, "one window is shown")
    check(twoArgEvents.contains { $0 == (0, 0) }, "initial two-arg onChange fired")
    check(twoArgEvents.contains { $0 == (0, 1) }, "updated two-arg onChange fired")
    check(oneArgEvents.contains(1), "one-arg onChange fired")
    print(failures == 0 ? "PASS: swiftui_gui_scene_onchange" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

SceneOnChangeApp.main()
