// A minimal SwiftUI App: the launch window is shown at the default size and its text view appears.
// The info lines are for comparing builds; they are not checked. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var appeared = 0
var textSize = CGSize.zero

struct LaunchApp: App {
    var body: some Scene {
        WindowGroup {
            Text("APPLAUNCH-MARK-2c81")
                .onAppear { appeared += 1 }
                .background {
                    GeometryReader { proxy in
                        Color.clear.onAppear { textSize = proxy.size }
                    }
                }
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
    let windows = NSApp.windows.filter(\.isVisible)
    let size = windows.first?.contentView?.frame.size ?? .zero
    print("info: visible windows \(windows.count)")
    print("info: title '\(windows.first?.title ?? "<none>")'")
    print("info: content size \(Int(size.width))x\(Int(size.height))")
    print("info: text size \(textSize.width)x\(textSize.height)")
    check(windows.count == 1, "one window is visible")
    check(size.width == 900 && size.height == 450, "its content is 900x450")
    check(appeared == 1, "the text view appeared once")
    check(textSize.width > 0 && textSize.height > 0, "the text has a size")
    print(failures == 0 ? "PASS: swiftui_gui_app_launch" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

LaunchApp.main()
