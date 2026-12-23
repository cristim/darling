// A container that shows its first child by position. The child must keep its
// @State while only its input changes, and a child with another id that takes
// its place must be shown, with fresh state. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var shown = ""
var increment: () -> Void = {}
var setName: (String) -> Void = { _ in }
var setNote: (String) -> Void = { _ in }

struct Row: View {
    let name: String
    let note: String
    @State private var count = 0

    var body: some View {
        shown = "\(name) \(note) \(count)"
        increment = { count += 1 }
        return Color.red
    }
}

struct FirstChild: _VariadicView_UnaryViewRoot {
    func body(children: _VariadicView.Children) -> some View {
        children[0]
    }
}

struct Root: View {
    @State private var name = "a"
    @State private var note = "1"

    var body: some View {
        _VariadicView.Tree(FirstChild()) {
            // The stack keeps the row's state in the subgraph that is reused.
            ForEach([name], id: \.self) { item in
                HStack { Row(name: item, note: note) }
            }
        }
        .frame(width: 200, height: 100)
        .onAppear {
            setName = { name = $0 }
            setNote = { note = $0 }
        }
    }
}

struct ChildApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

func run(_ steps: [() -> Void]) {
    guard let step = steps.first else {
        print(failures == 0 ? "PASS: swiftui_gui_placeholder_id" : "FAIL: \(failures) check(s)")
        exit(failures == 0 ? 0 : 1)
    }
    step()
    after(1) { run(Array(steps.dropFirst())) }
}

after(3) {
    run([
        {
            check(shown == "a 1 0", "the first child is shown (\(shown))")
            increment()
        },
        {
            check(shown == "a 1 1", "its state changes (\(shown))")
            setNote("2")
        },
        {
            check(shown == "a 2 1", "a new input keeps the state (\(shown))")
            setName("b")
        },
        { check(shown == "b 2 0", "another child takes its place (\(shown))") },
    ])
}

ChildApp.main()
