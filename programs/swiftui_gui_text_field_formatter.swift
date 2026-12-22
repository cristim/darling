// Three fields with a formatter: an integer with both callbacks, an empty
// optional integer and a text value the number formatter cannot show. Text that
// is not an integer must be dropped on Return; a number is written once. Take a
// screenshot at "info: screenshot now". The events are synthesized. Needs a
// window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_text_field_formatter" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var count = 3
var countWrites = 0
var optionalCount: Int?
var commits = 0
var editing: [Bool] = []

func decimalFormatter() -> NumberFormatter {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "en_US")
    return formatter
}

struct Root: View {
    @State private var value = count
    @State private var other = optionalCount

    var body: some View {
        VStack(spacing: 12) {
            TextField(
                "Count",
                value: Binding(get: { value }, set: { value = $0; count = $0; countWrites += 1 }),
                formatter: decimalFormatter(),
                onEditingChanged: { editing.append($0) },
                onCommit: { commits += 1 }
            )
            TextField(
                "Other",
                value: Binding(get: { other }, set: { other = $0; optionalCount = $0 }),
                formatter: decimalFormatter(),
                prompt: Text("optional")
            )
            TextField(value: .constant("abc"), formatter: decimalFormatter(), prompt: Text("unshown")) {
                Text("Text")
            }
        }
        .frame(width: 300)
        .padding()
    }
}

struct FieldApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func fields(in view: NSView) -> [NSTextField] {
    ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap { fields(in: $0) }
}

func press(_ characters: String, keyCode: UInt16, in window: NSWindow) {
    guard let event = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime(),
        windowNumber: window.windowNumber, context: nil, characters: characters,
        charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode
    ) else {
        print("FAIL: no key event")
        exit(1)
    }
    window.sendEvent(event)
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

func type(_ text: String, then window: NSWindow) {
    let codes: [Character: UInt16] = ["1": 18, "2": 19, "4": 21, "5": 23, "7": 26, ".": 47, "\r": 36]
    for character in text {
        press(String(character), keyCode: codes[character] ?? 0, in: window)
    }
}

func run(_ steps: [() -> Void]) {
    guard let step = steps.first else { finish() }
    step()
    after(1) { run(Array(steps.dropFirst())) }
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    let found = fields(in: content)
    func field(_ description: String, where matches: (NSTextField) -> Bool) -> NSTextField {
        guard let field = found.first(where: matches) else {
            print("FAIL: no field \(description)")
            exit(1)
        }
        return field
    }
    let other = field("optional") { $0.placeholderString == "optional" }
    let unshown = field("unshown") { $0.placeholderString == "unshown" }
    let number = field("count") { $0 !== other && $0 !== unshown }
    func edit(_ field: NSTextField, _ text: String) {
        window.makeFirstResponder(field)
        field.selectText(nil)
        type(text, then: window)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    run([
        {},
        {
            check(number.stringValue == "3", "the integer is formatted (\(number.stringValue))")
            check(other.stringValue == "", "the empty optional shows no text (\(other.stringValue))")
            check(unshown.stringValue == "", "a value without a string shows no text (\(unshown.stringValue))")
            print("info: screenshot now")
        },
        {}, {}, {}, {},
        { window.makeFirstResponder(number) },
        { press("\t", keyCode: 48, in: window) },
        { check(countWrites == 0, "passing through a field writes nothing (\(countWrites))") },
        { edit(number, "1.5") },
        {
            check(countWrites == 0, "typing writes nothing (\(countWrites))")
            type("\r", then: window)
        },
        {
            check(count == 3 && countWrites == 0, "1.5 is not written to an integer (\(count))")
            check(number.stringValue == "3", "the value's text comes back (\(number.stringValue))")
            check(commits == 1, "Return calls onCommit (\(commits))")
        },
        { edit(number, "42\r") },
        { window.makeFirstResponder(other) },
        {
            print("info: value \(count), writes \(countWrites), editing \(editing)")
            check(count == 42 && countWrites == 1, "Return and then leaving write once")
            check(editing.first == true && editing.contains(false), "onEditingChanged reports both ends")
        },
        { edit(other, "7\r") },
        { check(optionalCount == 7, "the optional takes a number (\(String(describing: optionalCount)))") },
    ])
}

FieldApp.main()
