// An alert whose title is a String, with a message and one button. The program
// presents it, reads the sheet's texts, presses the button and checks that the
// action ran and the binding went back to false. Needs a window server. Take a
// screenshot at "info: screenshot now": a sheet with the title, the message and
// a Remove button.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_alert_title" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

let alertTitle = "Remove the font?"
let alertMessage = "It can be added again."
var removals = 0
var presented = false

struct Root: View {
    @State private var isPresented = false

    var body: some View {
        Text("An alert with a String title")
            .padding()
            .alert(alertTitle, isPresented: $isPresented) {
                Button("Remove") { removals += 1 }
            } message: {
                Text(alertMessage)
            }
            .onChange(of: isPresented) { presented = $0 }
            .onAppear { after(2) { isPresented = true } }
    }
}

struct AlertTitleApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func buttons(in view: NSView) -> [NSButton] {
    ((view as? NSButton).map { [$0] } ?? []) + view.subviews.flatMap { buttons(in: $0) }
}

func texts(in view: NSView) -> [String] {
    ((view as? NSTextField).map { [$0.stringValue] } ?? []) + view.subviews.flatMap { texts(in: $0) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(6) {
    guard let window = NSApp.windows.first(where: { $0.attachedSheet != nil }),
          let content = window.attachedSheet?.contentView else {
        print("FAIL: no sheet")
        exit(1)
    }
    let shown = texts(in: content)
    print("info: texts \(shown)")
    check(shown.contains(alertTitle), "the sheet shows the title")
    check(shown.contains(alertMessage), "the sheet shows the message")
    check(presented, "the binding is true while shown")
    print("info: screenshot now")
    after(5) {
        guard let button = buttons(in: content).first(where: { $0.title == "Remove" }) else {
            print("FAIL: no Remove button")
            exit(1)
        }
        button.performClick(nil)
        after(2) {
            check(removals == 1, "the button runs its action once (\(removals))")
            check(!presented && window.attachedSheet == nil, "the alert is dismissed and the binding reset")
            finish()
        }
    }
}

AlertTitleApp.main()
