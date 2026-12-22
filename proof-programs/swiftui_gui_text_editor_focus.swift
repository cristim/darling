// A focused TextEditor. The program sets and clears the focus binding, moves
// the first responder, types, disables and removes the editor. Needs a window
// server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_text_editor_focus" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var isFocused = false
var typed = ""
var setFocused: ((Bool) -> Void)?
var setDisabled: ((Bool) -> Void)?
var remove: (() -> Void)?

struct Root: View {
    @State private var text = "text"
    @State private var other = ""
    @State private var disabled = false
    @State private var shown = true
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 8) {
            if shown {
                TextEditor(text: $text)
                    .focused($focused)
                    .disabled(disabled)
                    .frame(width: 300, height: 80)
            }
            TextField("Other", text: $other).frame(width: 200)
        }
        .padding()
        .onChange(of: focused) { isFocused = $0 }
        .onChange(of: text) { typed = $0 }
        .onAppear {
            setFocused = { focused = $0 }
            setDisabled = { disabled = $0 }
            remove = { shown = false }
        }
    }
}

struct TextEditorFocusApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func views<T: NSView>(_ type: T.Type, in view: NSView) -> [T] {
    ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { views(type, in: $0) }
}

/// Runs each step a second after the one before it.
func run(_ steps: [() -> Void]) {
    guard let step = steps.first else { finish() }
    step()
    after(1) { run(Array(steps.dropFirst())) }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible), let content = window.contentView,
          let editor = views(NSTextView.self, in: content).first(where: { !$0.isFieldEditor }),
          let field = views(NSTextField.self, in: content).first(where: { $0.isEditable }) else {
        print("FAIL: no window, editor or field")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    func focused() -> Bool { window.firstResponder === editor }

    run([
        { window.makeFirstResponder(nil) },
        { setFocused?(true) },
        {
            check(focused(), "setting the binding focuses the editor")
            editor.insertText("x")
        },
        {
            check(typed.contains("x"), "typing reaches the text binding")
            setFocused?(false)
        },
        {
            check(!focused(), "clearing the binding resigns")
            window.makeFirstResponder(editor)
        },
        {
            check(isFocused, "focusing the editor sets the binding")
            window.makeFirstResponder(field)
        },
        {
            check(!isFocused, "focusing another view clears the binding")
            setFocused?(true)
        },
        { setDisabled?(true) },
        {
            check(!focused() && !isFocused, "a disabled editor gives up the focus")
            setFocused?(true)
        },
        {
            check(!focused(), "a disabled editor takes no focus")
            setFocused?(false)
            setDisabled?(false)
        },
        { setFocused?(true) },
        {
            check(focused() && isFocused, "the enabled editor takes the focus again")
            remove?()
        },
        { check(!isFocused, "removing the focused editor clears the binding") },
    ])
}

TextEditorFocusApp.main()
