// focusedSceneValue, FocusedValue and FocusedBinding in window and toolbar views.
// Needs a window server. No menus: commands come with the next change.
// With the argument "late", only changes the name window A publishes and prints
// what the readers show.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

// Darling's crash report has no frames, so print them here.
@_silgen_name("backtrace")
func frames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32) -> Int32
@_silgen_name("backtrace_symbols_fd")
func printFrames(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32, _ descriptor: Int32)
let crashFrames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 64)
for number in [SIGSEGV, SIGBUS, SIGABRT] {
    signal(number) { number in
        signal(number, SIG_DFL)
        printFrames(crashFrames, frames(crashFrames, 64), 1)
        raise(number)
    }
}

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_focused_values" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

struct DocNameKey: FocusedValueKey {
    typealias Value = String
}

struct CountKey: FocusedValueKey {
    typealias Value = Binding<Int>
}

struct ActionKey: FocusedValueKey {
    typealias Value = () -> Void
}

extension FocusedValues {
    var docName: String? {
        get { self[DocNameKey.self] }
        set { self[DocNameKey.self] = newValue }
    }

    var count: Binding<Int>? {
        get { self[CountKey.self] }
        set { self[CountKey.self] = newValue }
    }

    var action: (() -> Void)? {
        get { self[ActionKey.self] }
        set { self[ActionKey.self] = newValue }
    }
}

var shown: [String: String] = [:]
var add: [String: () -> Void] = [:]
var openSecond: () -> Void = {}
var openEcho: () -> Void = {}
var renameA: () -> Void = {}
var echoBodies = 0
var echoSawAction = false
var performed = 0

struct Reader: View {
    @FocusedValue(\.docName) var docName
    @FocusedBinding(\.count) var count
    let id: String

    var body: some View {
        shown[id] = "\(docName ?? "none") \(count.map { "\($0)" } ?? "none")"
        add[id] = { count? += 1 }
        return Color.gray.frame(width: 40, height: 20)
    }
}

final class FocusView: NSView {
    override func acceptsFirstResponder() -> Bool { true }
}

struct FocusTarget: NSViewRepresentable {
    func makeNSView(context: Context) -> FocusView { FocusView() }
    func updateNSView(_ view: FocusView, context: Context) {}
}

struct Document: View {
    @Environment(\.openWindow) private var openWindow
    @State private var count: Int
    @State private var lateName: String?
    let name: String

    init(name: String, count: Int) {
        self.name = name
        _count = State(initialValue: count)
    }

    var body: some View {
        // Reading the state makes a write run the publisher again.
        shown["\(name).state"] = "\(count)"
        return VStack {
            Reader(id: "\(name).view")
            FocusTarget().frame(width: 40, height: 20)
            ScrollView {
                Reader(id: "\(name).pane")
                    .focusedSceneValue(\.count, $count)
            }
        }
        .focusedSceneValue(\.docName, lateName ?? name)
        .toolbar {
            ToolbarItem { Reader(id: "\(name).toolbar") }
        }
        .frame(width: 300, height: 200)
        .onAppear {
            if name == "A" {
                openSecond = { openWindow(id: "b") }
                openEcho = { openWindow(id: "c") }
                renameA = { lateName = "A late" }
            }
        }
    }
}

// The root reads what its pane publishes, and the pane gets a new closure from each root body.
struct Echo: View {
    @FocusedValue(\.action) var action

    var body: some View {
        echoBodies += 1
        echoSawAction = action != nil
        return ScrollView {
            Color.gray.frame(width: 40, height: 20)
                .focusedSceneValue(\.action) { performed += 1 }
        }
        .frame(width: 200, height: 100)
    }
}

struct FocusedValuesApp: App {
    var body: some Scene {
        Window("A", id: "a") {
            Document(name: "A", count: 0)
        }
        Window("B", id: "b") {
            Document(name: "B", count: 10)
        }
        Window("C", id: "c") {
            Echo()
        }
    }
}

func window(_ title: String) -> NSWindow {
    guard let window = NSApp.windows.first(where: { $0.title == title && $0.isVisible }) else {
        print("FAIL: no window \(title)")
        exit(1)
    }
    return window
}

func readers(_ name: String) -> [String] {
    ["view", "pane", "toolbar"].map { shown["\(name).\($0)"] ?? "missing" }
}

func focusView(in view: NSView) -> FocusView? {
    (view as? FocusView) ?? view.subviews.lazy.compactMap { focusView(in: $0) }.first
}

func checkWindows() {
    print("info: A \(readers("A")), B \(readers("B"))")
    check(readers("A") == ["A 0", "A 0", "A 0"], "A's view, pane and toolbar show A")
    check(readers("B") == ["B 10", "B 10", "B 10"], "B's view, pane and toolbar show B")
    let itemCount = window("A").toolbar?.items().count ?? 0
    check(itemCount == 1, "A's toolbar has its item (\(itemCount))")
    let first = window("A")
    first.makeKeyAndOrderFront(nil)
    let target = first.contentView.flatMap { focusView(in: $0) }
    check(target.map { first.makeFirstResponder($0) } == true, "a view in A takes the focus")
    add["A.view"]?()
    after(2) {
        add["A.view"]?()
        after(2) {
            print("info: A \(readers("A")), state \(shown["A.state"] ?? "missing")")
            check(shown["A.state"] == "2", "two writes through the binding change A's state")
            check(readers("A") == ["A 2", "A 2", "A 2"], "A's readers show the new count")
            check(shown["B.state"] == "10" && readers("B") == ["B 10", "B 10", "B 10"], "B is unchanged")
            openEcho()
            after(3, checkEcho)
        }
    }
}

func printLate() {
    print("info: before the change: A \(readers("A")), B \(readers("B"))")
    renameA()
    after(2) {
        print("info: after the change: A \(readers("A")), B \(readers("B"))")
        exit(0)
    }
}

func checkEcho() {
    let bodies = echoBodies
    print("info: echo bodies \(bodies)")
    check(echoSawAction, "the root sees its pane's action")
    after(2) {
        print("info: echo bodies later \(echoBodies)")
        check(echoBodies == bodies && echoBodies < 20, "reading and publishing a closure stops")
        finish()
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog, echo bodies \(echoBodies)")
    exit(1)
}

after(3) {
    NSApp.activate(ignoringOtherApps: true)
    _ = window("A")
    openSecond()
    after(3, CommandLine.arguments.dropFirst().first == "late" ? printLate : checkWindows)
}

FocusedValuesApp.main()
