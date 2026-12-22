// Size and position of a launched WindowGroup window. Needs a window server.
// No argument: no modifiers. Argument "defaults": defaultSize and defaultPosition.
// Argument "second": openWindow on a scene with a default position.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func near(_ a: CGFloat, _ b: CGFloat) -> Bool {
    abs(a - b) <= 1
}

struct PlainApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue
        }
    }
}

struct DefaultsApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue
        }
        .defaultSize(width: 600, height: 400)
        .defaultPosition(.bottomTrailing)
    }
}

var openWindow: OpenWindowAction?

struct OpenerView: View {
    @Environment(\.openWindow) private var action

    var body: some View {
        Color.blue.onAppear { openWindow = action }
    }
}

struct SecondApp: App {
    var body: some Scene {
        WindowGroup(id: "tool") {
            OpenerView()
        }
        .defaultSize(width: 300, height: 200)
        .defaultPosition(.bottomTrailing)
    }
}

let useDefaults = CommandLine.arguments.contains("defaults")
let opensSecond = CommandLine.arguments.contains("second")

func finish(_ name: String) -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_window_defaults \(name)" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func checkSecondWindow(_ first: NSWindow) {
    guard let openWindow else {
        print("FAIL: no openWindow action")
        exit(1)
    }
    let firstFrame = first.frame
    openWindow(id: "tool")
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
        let others = NSApp.windows.filter { $0.isVisible && $0 !== first }
        check(others.count == 1, "a second window is visible")
        print("info: first before \(firstFrame), after \(first.frame), second \(String(describing: others.first?.frame))")
        check(first.frame == firstFrame, "the first window did not move")
        check(others.first.map { $0.frame != firstFrame } == true, "the second window has another frame")
        finish("second")
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
    let windows = NSApp.windows.filter(\.isVisible)
    check(windows.count == 1, "one window is visible")
    guard let window = windows.first, let screen = NSScreen.main else {
        print("FAIL: no window or screen")
        exit(1)
    }
    if opensSecond {
        checkSecondWindow(window)
        return
    }
    let size = window.contentView?.frame.size ?? .zero
    let frame = window.frame
    let visible = screen.visibleFrame
    print("info: content size \(size), frame \(frame), visible frame \(visible)")
    print("info: content min \(window.contentMinSize), max \(window.contentMaxSize)")
    if useDefaults {
        check(near(size.width, 600) && near(size.height, 400), "content is the default size 600x400")
        check(near(frame.maxX, visible.maxX), "window is at the trailing edge")
        check(near(frame.minY, visible.minY), "window is at the bottom edge")
    } else {
        check(near(size.width, 900) && near(size.height, 450), "content is 900x450")
        check(near(frame.midX, visible.midX), "window is centered horizontally")
        check(near(frame.midY, visible.midY), "window is centered vertically")
    }
    let minSize = window.contentMinSize
    let maxSize = window.contentMaxSize
    check(maxSize.width > 10000 && maxSize.height > 10000, "content maximum is unbounded")
    check(minSize.width < 100 && minSize.height < 100, "content minimum is small")
    window.setContentSize(NSSize(width: 700, height: 500))
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        let resized = window.contentView?.frame.size ?? .zero
        check(near(resized.width, 700) && near(resized.height, 500), "content keeps a new window size")
        finish(useDefaults ? "defaults" : "plain")
    }
}

if opensSecond {
    SecondApp.main()
} else if useDefaults {
    DefaultsApp.main()
} else {
    PlainApp.main()
}
