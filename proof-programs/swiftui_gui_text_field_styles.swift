// Three text fields: a rounded one, a plain one and a formatted number with a
// square border. Tab passes through the number field without an edit, which must
// write nothing; then text is typed and Return writes once. Take a screenshot at
// "info: screenshot now". The events are synthesized. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_text_field_styles" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var number = 1.23456
var writes = 0

struct Root: View {
    @State private var name = ""
    @State private var note = ""
    @State private var value = number

    var body: some View {
        VStack(spacing: 12) {
            TextField("Name", text: $name, prompt: Text("rounded"))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            TextField("Note", text: $note, prompt: Text("plain"))
                .textFieldStyle(PlainTextFieldStyle())
            TextField(
                "Size",
                value: Binding(get: { value }, set: { value = $0; number = $0; writes += 1 }),
                format: .number.precision(.fractionLength(0 ... 2)).locale(Locale(identifier: "en_US")),
                prompt: Text("number")
            )
            .textFieldStyle(SquareBorderTextFieldStyle())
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

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    let found = fields(in: content)
    func field(_ prompt: String) -> NSTextField {
        guard let field = found.first(where: { $0.placeholderString == prompt }) else {
            print("FAIL: no field \(prompt)")
            exit(1)
        }
        return field
    }
    let rounded = field("rounded"), plain = field("plain"), size = field("number")
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        check(rounded.isBezeled && rounded.bezelStyle == .roundedBezel, "the rounded field has a rounded bezel")
        check(!plain.isBezeled && !plain.drawsBackground, "the plain field has no bezel or background")
        check(size.isBezeled && size.bezelStyle == .squareBezel, "the number field has a square bezel")
        check(size.stringValue == "1.23", "the number is formatted (\(size.stringValue))")
        print("info: screenshot now")
        after(5) {
            window.makeFirstResponder(size)
            after(1) {
                press("\t", keyCode: 48, in: window)
                after(1) {
                    check(size.currentEditor() == nil, "Tab leaves the number field")
                    check(writes == 0, "passing through it writes nothing (\(writes))")
                    window.makeFirstResponder(size)
                    size.selectText(nil)
                    press("4", keyCode: 21, in: window)
                    press("2", keyCode: 19, in: window)
                    after(1) {
                        check(writes == 0, "typing writes nothing (\(writes))")
                        press("\r", keyCode: 36, in: window)
                        after(1) {
                            window.makeFirstResponder(rounded)
                            after(1) {
                                print("info: value \(number), writes \(writes)")
                                check(number == 42 && writes == 1, "Return and then leaving write once")
                                finish()
                            }
                        }
                    }
                }
            }
        }
    }
}

FieldApp.main()
