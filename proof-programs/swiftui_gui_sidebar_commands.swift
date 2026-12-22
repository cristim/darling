// SidebarCommands. Needs a window server. Run once per mode:
//   (no argument)  Toggle Sidebar is disabled until a native split view answers
//   removed        commandsRemoved() leaves no View menu
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "sidebar"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_sidebar_commands" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

struct SidebarApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue.frame(width: 400, height: 300)
        }
        .commands {
            SidebarCommands()
        }
    }
}

struct RemovedApp: App {
    var body: some Scene {
        WindowGroup {
            Color.blue.frame(width: 400, height: 300)
        }
        .commands {
            SidebarCommands()
        }
        .commandsRemoved()
    }
}

// What AppKit does before it shows the View menu.
func openViewMenu() -> NSMenu {
    guard let items = NSApp.mainMenu?.items, items.count > 1, let menu = items[1].submenu else {
        print("FAIL: no View menu")
        exit(1)
    }
    menu.delegate?.menuNeedsUpdate?(menu)
    menu.update()
    return menu
}

func press(_ window: NSWindow?) {
    let event = NSEvent.keyEvent(
        with: .keyDown,
        location: .zero,
        modifierFlags: [.command, .option],
        timestamp: 0,
        windowNumber: window?.windowNumber ?? 0,
        context: nil,
        characters: "s",
        charactersIgnoringModifiers: "s",
        isARepeat: false,
        keyCode: 1
    )!
    NSApp.sendEvent(event)
}

var splitWindow: NSWindow?
let split = NSSplitViewController()

func showSplitWindow() {
    let sidebar = NSViewController()
    sidebar.view = NSView(frame: NSRect(x: 0, y: 0, width: 150, height: 300))
    let content = NSViewController()
    let text = NSTextView(frame: NSRect(x: 0, y: 0, width: 300, height: 300))
    content.view = text
    split.addSplitViewItem(NSSplitViewItem(sidebarWithViewController: sidebar))
    split.addSplitViewItem(NSSplitViewItem(viewController: content))
    let window = NSWindow(contentViewController: split)
    window.makeKeyAndOrderFront(nil)
    window.makeFirstResponder(text)
    splitWindow = window
}

func collapsed() -> Int {
    split.splitViewItems[0].isCollapsed ? 1 : 0
}

func checkWithoutSplitView() {
    let titles = NSApp.mainMenu?.items.dropFirst().compactMap { $0.submenu?.title } ?? []
    check(titles == ["View"], "a View menu follows the app menu")
    let menu = openViewMenu()
    let item = menu.items.first
    check(menu.items.count == 1 && item?.title == "Toggle Sidebar", "with one item, Toggle Sidebar")
    check(item?.keyEquivalent == "s", "with key S")
    check(
        item.map { UInt($0.keyEquivalentModifierMask) } == NSEvent.ModifierFlags([.command, .option]).rawValue,
        "and modifiers Option-Command"
    )
    check(item?.action == Selector(("toggleSidebar:")) && item?.target == nil, "sending toggleSidebar: to nil")
    print("info: enabled=\(item?.isEnabled == true ? 1 : 0)")
    check(item?.isEnabled == false, "disabled while nothing answers")
    press(NSApp.keyWindow)
}

func checkWithSplitView() {
    print("info: key window is the split window: \(NSApp.keyWindow === splitWindow)")
    press(splitWindow)
    after(1) {
        print("info: collapsed=\(collapsed())")
        check(collapsed() == 1, "Option-Command-S collapses the sidebar, the menu not opened since")
        press(splitWindow)
        after(1) {
            print("info: collapsed=\(collapsed())")
            check(collapsed() == 0, "and brings it back")
            let menu = openViewMenu()
            check(menu.items.first?.isEnabled == true, "the opened menu has the item enabled")
            menu.performActionForItem(at: 0)
            after(1) {
                check(collapsed() == 1, "choosing it collapses the sidebar")
                finish()
            }
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    if mode == "removed" {
        check(NSApp.mainMenu == nil, "no main menu for removed commands")
        finish()
    }
    checkWithoutSplitView()
    after(1) {
        showSplitWindow()
        after(1, checkWithSplitView)
    }
}

if mode == "removed" {
    RemovedApp.main()
} else {
    SidebarApp.main()
}
