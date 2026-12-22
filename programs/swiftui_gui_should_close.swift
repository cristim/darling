// Scene.windowShouldClose. Needs a window server. performClose: is sent twice:
// the closure of the first App.body answers false, which keeps the window, and
// changes state, so that the closure of the next body answers true.
import AppKit
@_spi(Private) import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_should_close" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var answers: [Bool] = []

struct CloseApp: App {
    @State private var allows = false

    var body: some Scene {
        let seen = allows
        WindowGroup {
            Color.red
        }
        .windowShouldClose {
            print("info: asked, answering \(seen)")
            answers.append(seen)
            allows = true
            return seen
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible) else {
        print("FAIL: no window")
        exit(1)
    }
    check(window.delegate == nil, "the window has no delegate")
    window.performClose(nil)
    check(answers == [false], "the closure was asked once")
    check(window.isVisible, "false keeps the window")
    after(1) {
        window.performClose(nil)
        check(answers == [false, true], "the closure of the newest body was asked")
        check(!window.isVisible, "true closes the window")
        finish()
    }
}

CloseApp.main()
