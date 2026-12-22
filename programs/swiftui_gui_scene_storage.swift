// SceneStorage across launches. Needs a window server. Run in this order in one prefix, after
// deleting the program's defaults:
//   write    (or no argument) sets values by clicking buttons in the launch window, in a second
//            window of the group and in a window with a presented value, then quits
//   read     the launch window shows what write set, the other windows show the defaults; closes
//            the launch window and quits
//   closed   the launch window shows the defaults again
//   change   clicks "count" once, waits, and ends with _exit, so the app never quits
//   changed  the launch window shows what change set
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "write"
let defaultText = "flag=false count=0 title=none choice=first"
let writtenText = "flag=true count=2 title=written choice=second"
let changedText = "flag=false count=1 title=none choice=first"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finishLine() {
    print(failures == 0 ? "PASS: swiftui_gui_scene_storage \(mode)" : "FAIL: \(failures) check(s)")
}

func quit() {
    finishLine()
    NSApp.terminate(nil)
}

// One entry per window, in the order in which the windows first showed their values.
var order: [UUID] = []
var texts: [UUID: String] = [:]
var openWindow: OpenWindowAction?
var windows: [NSWindow] = []

func record(_ id: UUID, _ text: String) {
    if texts[id] == nil { order.append(id) }
    texts[id] = text
}

func text(_ index: Int) -> String {
    index < order.count ? texts[order[index]] ?? "" : "<no window>"
}

enum Choice: String {
    case first, second
}

struct Values: View {
    @State private var id = UUID()
    @SceneStorage("flag") private var flag = false
    @SceneStorage("count") private var count = 0
    @SceneStorage("title") private var title = "none"
    @SceneStorage("choice") private var choice = Choice.first
    @Environment(\.openWindow) private var action

    var body: some View {
        let _ = record(id, "flag=\(flag) count=\(count) title=\(title) choice=\(choice.rawValue)")
        VStack(spacing: 0) {
            row("flag") { flag = true }
            row("count") { count += 1 }
            row("title") { title = "written" }
            row("choice") { choice = .second }
        }
        .onAppear { openWindow = action }
    }

    private func row(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label).frame(width: 300, height: 40)
        }
        .buttonStyle(.plain)
    }
}

struct SceneStorageApp: App {
    var body: some Scene {
        WindowGroup(id: "main") {
            Values()
        }
        WindowGroup(id: "doc", for: Int.self) { _ in
            Values()
        }
    }
}

var clickTime: TimeInterval = 0

func printState(_ label: String) {
    let ids = order.map { String($0.uuidString.prefix(8)) }
    print("info: \(label): order \(ids)")
    print("info: \(label): texts \((0..<order.count).map { text($0) })")
    print("info: \(label): key windows \(windows.map { $0.isKeyWindow })")
}

/// Clicks one of the four 40 point rows, which are centered in the window.
func click(row: Int, in window: Int) {
    guard window < windows.count, let content = windows[window].contentView else {
        check(false, "window \(window) exists")
        return
    }
    let target = windows[window]
    printState("before click on row \(row) of window \(window)")
    target.makeKeyAndOrderFront(nil)
    print("info: key windows at the click \(windows.map { $0.isKeyWindow })")
    clickTime += 2
    let location = NSPoint(x: content.frame.width / 2, y: content.frame.height / 2 + (1.5 - CGFloat(row)) * 40)
    for (number, type) in [NSEvent.EventType.leftMouseDown, .leftMouseUp].enumerated() {
        guard let event = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: [],
            timestamp: clickTime + Double(number) / 10, windowNumber: target.windowNumber, context: nil,
            eventNumber: number + 1, clickCount: 1, pressure: number == 0 ? 1 : 0
        ) else {
            check(false, "mouse event created")
            return
        }
        target.sendEvent(event)
    }
}

func noteNewWindows() {
    windows += NSApp.windows.filter { window in
        window.isVisible && !windows.contains { $0 === window }
    }
}

func run(_ steps: [() -> Void]) {
    guard let step = steps.first else { return }
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        noteNewWindows()
        printState("step, \(steps.count) left")
        step()
        run(Array(steps.dropFirst()))
    }
}

let openOthers: [() -> Void] = [
    { openWindow?.callAsFunction(id: "main") },
    { openWindow?.callAsFunction(id: "doc", value: 1) },
    {
        check(windows.count == 3, "three windows are open")
        check(text(1) == defaultText, "a second window of the group shows the defaults")
        check(text(2) == defaultText, "a window with a presented value shows the defaults")
    },
]

switch mode {
case "read":
    run([
        {
            print("restored=\(text(0))")
            check(text(0) == writtenText, "the launch window restores the written values")
        },
    ] + openOthers + [
        { windows.first?.close() },
        {
            check(NSApp.windows.filter(\.isVisible).count == 2, "the launch window closed")
            quit()
        },
    ])
case "closed":
    run([
        {
            check(text(0) == defaultText, "a closed window's values are gone")
            finishLine()
            exit(failures == 0 ? 0 : 1)
        },
    ])
case "change":
    run([
        {
            check(text(0) == defaultText, "nothing is saved before the change")
            click(row: 1, in: 0)
        },
        {
            check(text(0) == changedText, "the button changes the value")
            print("info: defaults \(String(describing: UserDefaults.standard.dictionary(forKey: "SceneStorage.id.main")))")
            finishLine()
            _exit(failures == 0 ? 0 : 1)
        },
    ])
case "changed":
    run([
        {
            check(text(0) == changedText, "a change is saved without quitting")
            finishLine()
            exit(failures == 0 ? 0 : 1)
        },
    ])
default:
    run([
        {
            check(text(0) == defaultText, "the launch window starts with the defaults")
            for row in [0, 1, 1, 2, 3] {
                click(row: row, in: 0)
            }
        },
        { check(text(0) == writtenText, "the buttons change the values") },
    ] + openOthers + [
        {
            click(row: 1, in: 1)
            click(row: 0, in: 2)
        },
        {
            check(text(0) == writtenText, "the launch window is unaffected by the others")
            check(text(1) == changedText, "the second window has its own values")
            check(text(2) == "flag=true count=0 title=none choice=first", "the presented window has its own values")
            quit()
        },
    ])
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

SceneStorageApp.main()
