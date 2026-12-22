// The Window scene. Needs a window server. Run once per mode:
//   (no argument)  openWindow(id:) never makes a second window of a Window and
//                  brings the open one to the front; miniaturizing needs a window manager
//   quit           closing the primary Window ends the app
//   delegate       a user delegate that answers false keeps the app running
//   group          with a WindowGroup first, the app delegate gives no answer
// Add the argument wm under a window manager: a window that does not miniaturize
// then fails instead of being skipped.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first { $0 != "wm" } ?? "open"
let hasWindowManager = CommandLine.arguments.contains("wm")

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_window_scene \(mode)" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

func visibleWindows() -> [NSWindow] {
    NSApp.windows.filter(\.isVisible)
}

var openWindow: OpenWindowAction?
var asked = 0

struct OpenerView: View {
    @Environment(\.openWindow) private var action

    var body: some View {
        Color.blue.onAppear { openWindow = action }
    }
}

// String variables select the StringProtocol initializer.
let mainTitle: String = "Main Window"
let toolTitle: String = "Tool Window"

struct WindowApp: App {
    var body: some Scene {
        Window(mainTitle, id: "main") {
            OpenerView()
        }
        Window(toolTitle, id: "tool") {
            Color.red
        }
    }
}

final class KeepRunningDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        asked += 1
        return false
    }
}

struct DelegateApp: App {
    @NSApplicationDelegateAdaptor(KeepRunningDelegate.self) private var delegate

    var body: some Scene {
        Window(mainTitle, id: "main") {
            Color.blue
        }
    }
}

struct GroupApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue
        }
        Window(toolTitle, id: "tool") {
            Color.red
        }
    }
}

func checkOpening() {
    guard let openWindow, let main = visibleWindows().first else {
        print("FAIL: no window or openWindow action")
        exit(1)
    }
    check(visibleWindows().count == 1, "one window at launch")
    check(main.title == mainTitle, "it has the scene's title")
    openWindow(id: "main")
    openWindow(id: "main")
    after(2) {
        check(visibleWindows().count == 1, "opening the open window twice makes no other")
        openWindow(id: "tool")
        openWindow(id: "tool")
        after(2) {
            let tools = visibleWindows().filter { $0 !== main }
            check(tools.count == 1, "opening a closed window twice makes one")
            check(tools.first?.title == toolTitle, "it has the scene's title")
            tools.first?.close()
            after(1) {
                openWindow(id: "tool")
                after(2) {
                    check(visibleWindows().count == 2, "a closed window opens again")
                    checkBringingToFront(main, openWindow)
                }
            }
        }
    }
}

func checkBringingToFront(_ main: NSWindow, _ openWindow: OpenWindowAction) {
    let count = visibleWindows().count
    check(NSApp.orderedWindows.first !== main, "the other window is in front")
    openWindow(id: "main")
    after(2) {
        check(NSApp.orderedWindows.first === main, "opening the open window brings it to the front")
        check(visibleWindows().count == count, "the window count is unchanged")
        // Miniaturizing needs a window manager.
        main.miniaturize(nil)
        after(2) {
            guard main.isMiniaturized else {
                if hasWindowManager {
                    check(false, "the window miniaturized")
                } else {
                    print("SKIP: no window manager")
                }
                finish()
            }
            openWindow(id: "main")
            after(2) {
                check(!main.isMiniaturized, "opening a miniaturized window restores it")
                check(NSApp.orderedWindows.first === main, "the restored window is in front")
                check(visibleWindows().count == count, "the window count is unchanged")
                finish()
            }
        }
    }
}

let terminationObserver = NotificationCenter.default.addObserver(
    forName: NSApplication.willTerminateNotification,
    object: nil,
    queue: nil
) { _ in
    check(mode == "quit", "the app terminates only in quit mode")
    finish()
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    let answers = (NSApp.delegate as? NSObject)?.responds(
        to: #selector(NSApplicationDelegate.applicationShouldTerminateAfterLastWindowClosed(_:))
    ) == true
    switch mode {
    case "quit":
        check(answers, "the app delegate answers for a primary Window")
        visibleWindows().first?.performClose(nil)
        after(5) {
            check(false, "closing the primary Window ends the app")
            finish()
        }
    case "delegate":
        check(answers, "the app delegate answers")
        visibleWindows().first?.performClose(nil)
        after(5) {
            check(visibleWindows().isEmpty, "the window closed")
            check(asked > 0, "the user's delegate was asked")
            finish()
        }
    case "group":
        check(!answers, "the app delegate gives no answer")
        finish()
    default:
        checkOpening()
    }
}

switch mode {
case "delegate":
    DelegateApp.main()
case "group":
    GroupApp.main()
default:
    WindowApp.main()
}
