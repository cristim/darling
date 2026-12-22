// onCommand and onMoveCommand on focused views: sendAction, a menu item,
// doCommand(by:), delete:, Escape, an arrow key, nesting, a nil action and a
// disabled view.
// Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_oncommand" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

let fire = NSSelectorFromString("guestFire:")
let delete = NSSelectorFromString("delete:")
let cancel = NSSelectorFromString("cancelOperation:")

var fired = 0
var outerRuns = 0
var deleted = 0
var cancelled = 0
var shownCount = 0
var moves: [MoveCommandDirection] = []
var setFocus: (Int) -> Void = { _ in }
var disableFirst: () -> Void = {}

struct RedProbe: View {
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        let _ = print("info: first view isFocused=\(isFocused)")
        Color.red
    }
}

// What the command reaches: the key window and the responder chain.
func describe(_ label: String) {
    guard let window = NSApp.windows.first(where: \.isVisible) else { return }
    print("info: \(label): key=\(String(describing: window.value(forKey: "isKeyWindow"))) "
        + "appKeyWindow=\(NSApp.value(forKey: "keyWindow") != nil)")
    var responder = window.value(forKey: "firstResponder") as? NSResponder
    while let current = responder {
        print("info:   \(type(of: current)) fire=\(current.responds(to: fire)) delete=\(current.responds(to: delete))")
        responder = current.value(forKey: "nextResponder") as? NSResponder
    }
}

struct Root: View {
    @FocusState private var focus: Int?
    @State private var count = 0
    @State private var disabled = false

    var body: some View {
        let _ = (shownCount = count)
        VStack(spacing: 12) {
            RedProbe().frame(width: 60, height: 60)
                .focusable()
                .focused($focus, equals: 1)
                .onCommand(fire) {
                    count += 1
                    fired += 1
                }
                .onCommand(delete) { deleted += 1 }
                .onCommand(cancel) { cancelled += 1 }
                .onMoveCommand { moves.append($0) }
                .disabled(disabled)
            Color.blue.frame(width: 60, height: 60)
                .focusable()
                .focused($focus, equals: 2)
            Color.green.frame(width: 60, height: 60)
                .focusable()
                .focused($focus, equals: 3)
                .onCommand(fire, perform: nil)
                .onCommand(fire) { outerRuns += 1 }
        }
        .padding()
        .onAppear {
            setFocus = { focus = $0 }
            disableFirst = { disabled = true }
        }
    }
}

struct OnCommandApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

let menu = NSMenu(title: "Commands")
let item = menu.addItem(withTitle: "Fire", action: fire, keyEquivalent: "")

func menuIsEnabled() -> Bool {
    menu.update()
    return item.isEnabled
}

func send(_ selector: Selector) -> Bool {
    NSApp.sendAction(selector, to: nil, from: nil)
}

func press(_ characters: String, _ keyCode: UInt16, _ flags: NSEvent.ModifierFlags, in window: NSWindow) {
    guard let event = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: flags, timestamp: ProcessInfo.processInfo.systemUptime(),
        windowNumber: window.windowNumber, context: nil, characters: characters,
        charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode
    ) else {
        print("FAIL: no key event")
        exit(1)
    }
    window.sendEvent(event)
}

func checkDisabled() {
    setFocus(1)
    after(1) {
        check(menuIsEnabled(), "the menu item is enabled again with focus back")
        disableFirst()
        after(1) {
            let handled = send(fire)
            print("info: handled=\(handled ? 1 : 0)")
            check(!handled && fired == 2, "a disabled view does not handle the command")
            finish()
        }
    }
}

func checkNil() {
    setFocus(3)
    after(1) {
        check(!menuIsEnabled(), "an inner nil action disables the menu item")
        _ = send(fire)
        check(outerRuns == 0, "and keeps the outer handler from running")
        checkDisabled()
    }
}

func checkWithoutHandler() {
    setFocus(2)
    after(1) {
        let handled = send(fire)
        print("info: handled=\(handled ? 1 : 0)")
        check(!handled && fired == 2, "a focused view without a handler does not handle the command")
        check(!menuIsEnabled(), "and the menu item is disabled")
        checkNil()
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let window = NSApp.windows.first(where: \.isVisible) else {
        print("FAIL: no window")
        exit(1)
    }
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    setFocus(1)
    after(1) {
        describe("after focusing the first view")
        check(menuIsEnabled(), "the menu item is enabled with focus")
        menu.performActionForItem(at: 0)
        print("info: fired=\(fired)")
        check(fired == 1, "choosing the menu item runs the handler")
        window.firstResponder.doCommand(by: fire)
        check(fired == 2, "doCommand(by:) runs the handler")
        check(send(delete) && deleted == 1, "delete: runs the handler")
        press("\u{1b}", 53, [], in: window)
        check(cancelled == 1, "Escape runs the cancelOperation: handler")
        press("\u{f700}", 126, [.numericPad, .function], in: window)
        check(moves == [.up], "an arrow key runs the move command")
        after(1) {
            check(shownCount == 2, "the handler's state change reaches the view (\(shownCount))")
            checkWithoutHandler()
        }
    }
}

OnCommandApp.main()
