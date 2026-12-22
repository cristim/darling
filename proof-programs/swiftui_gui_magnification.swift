// Launch check only: a pinch cannot be made under Xvfb, so the gesture's
// values are not exercised here. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var appeared = false

struct Root: View {
    var body: some View {
        Color.blue
            .frame(width: 200, height: 200)
            .gesture(
                MagnificationGesture()
                    .onChanged { print("info: scale=\($0)") }
                    .onEnded { print("info: ended at \($0)") }
            )
            .onAppear { appeared = true }
    }
}

struct MagnificationApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
    check(appeared && NSApp.windows.contains(where: \.isVisible), "the body was evaluated with the gesture")
    check(MagnificationGesture().minimumScaleDelta == 0.01, "the default minimum scale delta is 0.01")
    print(failures == 0 ? "PASS: swiftui_gui_magnification" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

MagnificationApp.main()
