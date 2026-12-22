// CommandMenu and the main menu. Needs a window server. Run once per mode:
//   (no argument)  items, shortcuts, state, and a menu removed by state
//   removed        commandsRemoved() leaves no main menu
//   own            a main menu the app already has is left as it is
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "menus"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_command_menu" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var fired = 0
var labelled = 0
var extra = 0

struct CountButton: View {
    @State private var count = 0

    var body: some View {
        Button("Count \(count)") { count += 1 }
    }
}

struct MenuApp: App {
    @State private var name = "Tools"
    @State private var key = "k"
    @State private var disabled = false
    @State private var choice = 1
    @State private var showsExtra = true

    var body: some Scene {
        WindowGroup {
            Color.blue.frame(width: 400, height: 300)
        }
        .commands {
            CommandMenu(name) {
                Button("Fire") { fired += 1 }
                    .keyboardShortcut(KeyEquivalent(Character(key)))
                    .disabled(disabled)
                Divider()
                Button(action: { labelled += 1 }) {
                    Label("Labelled", systemImage: "star")
                }
                CountButton()
                Picker("Size", selection: $choice) {
                    Text("Small").tag(1)
                }
            }
            // Before Control, so that the search for Command-E reaches it first.
            if showsExtra {
                CommandMenu("Extra") {
                    Button("Extra") { extra += 1 }
                        .keyboardShortcut("e")
                }
            }
            CommandMenu("Control") {
                Button("Disable") { disabled = true }
                Button("Rekey") {
                    disabled = false
                    key = "j"
                }
                Button("Rename") { name = "Gadgets" }
                Button("Drop") { showsExtra = false }
                Button("Restore") { showsExtra = true }
            }
        }
    }
}

func submenu(_ index: Int) -> NSMenu {
    guard let items = NSApp.mainMenu?.items, items.indices.contains(index), let menu = items[index].submenu else {
        print("FAIL: no menu at \(index)")
        exit(1)
    }
    return menu
}

// The menu with this title, as it is in the bar.
func submenu(_ title: String) -> NSMenu {
    submenu(NSApp.mainMenu?.items.firstIndex { $0.submenu?.title == title } ?? -1)
}

// What AppKit does before it shows a menu.
func open(_ menu: NSMenu) -> NSMenu {
    menu.delegate?.menuNeedsUpdate?(menu)
    return menu
}

func titles(_ menu: NSMenu) -> [String] {
    menu.items.map { $0.title.isEmpty ? "-" : $0.title }
}

func choose(_ menu: NSMenu, _ title: String) {
    guard let index = menu.items.firstIndex(where: { $0.title == title }) else {
        print("FAIL: no item \(title) in \(titles(menu))")
        exit(1)
    }
    menu.performActionForItem(at: index)
}

func press(_ key: String, _ keyCode: UInt16) {
    let event = NSEvent.keyEvent(
        with: .keyDown,
        location: .zero,
        modifierFlags: .command,
        timestamp: 0,
        windowNumber: NSApp.windows.first(where: \.isVisible)?.windowNumber ?? 0,
        context: nil,
        characters: key,
        charactersIgnoringModifiers: key,
        isARepeat: false,
        keyCode: keyCode
    )!
    NSApp.sendEvent(event)
}

func checkState() {
    guard let item = NSApp.mainMenu?.items[1] else { finish() }
    choose(submenu(1), "Count 0")
    after(1) {
        check(titles(open(submenu(1))).contains("Count 1"), "the content's state changes the item")
        choose(submenu("Control"), "Rename")
        after(1) {
            check(NSApp.mainMenu?.items[1] === item, "a new App.body keeps the menu item")
            check(item.title == "Gadgets", "and gives it its new title")
            check(titles(open(submenu(1))).contains("Count 1"), "and keeps the content's state")
            checkRemoval()
        }
    }
}

func barTitles() -> [String] {
    NSApp.mainMenu?.items.dropFirst().compactMap { $0.submenu?.title } ?? []
}

// The bar still shows the menu when the key is pressed: the state that removes it
// has not reached the app delegate yet.
func checkRemoval() {
    let menu = submenu("Extra")
    choose(submenu("Control"), "Drop")
    press("e", 14)
    check(extra == 0, "a shortcut of a menu removed by state does not fire")
    check(menu.delegate == nil && menu.items.isEmpty, "and the menu is cut off at once")
    after(1) {
        press("e", 14)
        print("info: after Drop \(barTitles())")
        check(barTitles() == ["Gadgets", "Control"], "the removed menu leaves the bar")
        choose(submenu("Control"), "Restore")
        after(1) {
            print("info: after Restore \(barTitles())")
            check(barTitles() == ["Gadgets", "Extra", "Control"], "a restored menu returns to its place")
            finish()
        }
    }
}

func checkShortcuts() {
    press("k", 40)
    after(1) {
        check(fired == 1, "Command-K fires")
        choose(submenu("Control"), "Disable")
        after(1) {
            press("k", 40)
            after(1) {
                check(fired == 1, "not once the state disabled the button")
                choose(submenu("Control"), "Rekey")
                after(1) {
                    press("j", 38)
                    after(1) {
                        check(fired == 2, "a shortcut changed by state fires, the menu not opened")
                        checkState()
                    }
                }
            }
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

struct RemovedApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue.frame(width: 400, height: 300)
        }
        .commands {
            CommandMenu("Gone") {
                Button("Fire") { fired += 1 }
            }
        }
        .commandsRemoved()
    }
}

func checkMenus() {
    let menus = NSApp.mainMenu?.items.compactMap { $0.submenu?.title } ?? []
    print("info: main menu \(menus)")
    check(menus.count == 4 && Array(menus.dropFirst()) == ["Tools", "Extra", "Control"], "the command menus follow the app menu")
    let tools = submenu(1)
    print("info: tools \(titles(tools))")
    check(titles(tools) == ["Fire", "-", "Labelled", "Count 0"], "buttons and divider, no Picker")
    choose(tools, "Labelled")
    after(1) {
        check(labelled == 1, "a button with a Label runs its action")
        checkShortcuts()
    }
}

var ownMenu: NSMenu?
if mode == "own" {
    _ = NotificationCenter.default.addObserver(
        forName: NSApplication.willFinishLaunchingNotification, object: nil, queue: nil
    ) { _ in
        ownMenu = NSMenu(title: "Own")
        NSApp.mainMenu = ownMenu
    }
}

after(3) {
    switch mode {
    case "removed":
        check(NSApp.mainMenu == nil, "no main menu for removed commands")
        finish()
    case "own":
        check(ownMenu != nil && NSApp.mainMenu === ownMenu, "the app's own menu is left")
        check(ownMenu?.numberOfItems == 0, "and gets no command menu")
        finish()
    default:
        checkMenus()
    }
}

if mode == "removed" {
    RemovedApp.main()
} else {
    MenuApp.main()
}
