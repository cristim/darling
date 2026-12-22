// The Settings scene and commandsRemoved. Needs a window server. Run once per mode:
//   (no argument)  Settings is not shown at launch; the app menu opens one
//                  content-sized window and Command-Comma reuses it
//   only           an app with only a Settings scene launches without a window
//   removed        commandsRemoved() takes the Settings item out of the menu
//   first          as with no argument, with Settings listed first
//   own            a main menu the app already has is left as it is
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "settings"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_settings" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

func near(_ size: NSSize, _ width: CGFloat, _ height: CGFloat) -> Bool {
    abs(size.width - width) <= 1 && abs(size.height - height) <= 1
}

func visibleWindows() -> [NSWindow] {
    NSApp.windows.filter(\.isVisible)
}

func appMenu() -> NSMenu {
    guard let menu = NSApp.mainMenu?.items.first?.submenu else {
        print("FAIL: no app menu")
        exit(1)
    }
    print("info: app menu \(menu.items.map(\.title))")
    return menu
}

func settingsIndex(_ menu: NSMenu) -> Int? {
    menu.items.firstIndex { $0.title.hasPrefix("Settings") }
}

func hasQuit(_ menu: NSMenu) -> Bool {
    menu.items.contains { $0.action == #selector(NSApplication.terminate(_:)) }
}

struct MainContent: View {
    var body: some View {
        Color.blue.frame(width: 400, height: 300)
    }
}

struct SettingsContent: View {
    var body: some View {
        Color.red.frame(width: 320, height: 200)
    }
}

struct SettingsApp: App {
    var body: some Scene {
        WindowGroup {
            MainContent()
        }
        Settings {
            SettingsContent()
        }
    }
}

struct OnlySettingsApp: App {
    var body: some Scene {
        Settings {
            SettingsContent()
        }
    }
}

struct SettingsFirstApp: App {
    var body: some Scene {
        Settings {
            SettingsContent()
        }
        WindowGroup {
            MainContent()
        }
    }
}

struct RemovedApp: App {
    var body: some Scene {
        WindowGroup {
            MainContent()
        }
        Settings {
            SettingsContent()
        }
        .commandsRemoved()
    }
}

func openFromMenu() {
    let menu = appMenu()
    guard let index = settingsIndex(menu) else {
        print("FAIL: no Settings item")
        exit(1)
    }
    menu.performActionForItem(at: index)
}

func checkSettingsWindow(_ window: NSWindow) {
    let size = window.contentView?.frame.size ?? .zero
    print("info: settings title \(window.title), size \(size)")
    print("info: content min \(window.contentMinSize), max \(window.contentMaxSize)")
    check(window.title.hasSuffix(" Settings"), "the settings window is titled after the app")
    check(near(size, 320, 200), "the settings window has its content's size")
    check(near(window.contentMinSize, 320, 200), "its minimum is the content's")
    check(near(window.contentMaxSize, 320, 200), "its maximum is the content's")
}

func checkSettings() {
    check(visibleWindows().count == 1, "only the main window at launch")
    guard let main = visibleWindows().first else { finish() }
    let size = main.contentView?.frame.size ?? .zero
    print("info: main size \(size), frame \(main.frame.size)")
    // 400 x 300, or the default window size where that is implemented. The menu bar adds to the frame.
    check(size.width >= 400 && size.height >= 300 && main.frame.height > size.height,
          "the menu does not clip the main window's content")
    let menu = appMenu()
    check(settingsIndex(menu).map { menu.items[$0].keyEquivalent } == ",", "Settings has Command-Comma")
    check(hasQuit(menu), "the app menu has Quit")
    openFromMenu()
    openFromMenu()
    after(2) {
        let settings = visibleWindows().filter { $0 !== main }
        check(settings.count == 1, "choosing Settings twice makes one window")
        guard let window = settings.first else { finish() }
        checkSettingsWindow(window)
        main.makeKeyAndOrderFront(nil)
        after(1) {
            let event = NSEvent.keyEvent(
                with: .keyDown,
                location: .zero,
                modifierFlags: .command,
                timestamp: 0,
                windowNumber: main.windowNumber,
                context: nil,
                characters: ",",
                charactersIgnoringModifiers: ",",
                isARepeat: false,
                keyCode: 43
            )!
            check(NSApp.mainMenu?.performKeyEquivalent(with: event) == true, "the menu takes Command-Comma")
            after(2) {
                check(visibleWindows().count == 2, "Command-Comma makes no other window")
                check(NSApp.orderedWindows.first === window, "Command-Comma brings it to the front")
                window.close()
                after(1) {
                    check(visibleWindows().count == 1, "the settings window closed")
                    openFromMenu()
                    after(2) {
                        check(visibleWindows().count == 2, "a closed settings window opens again")
                        finish()
                    }
                }
            }
        }
    }
}

func checkOnlySettings() {
    check(visibleWindows().isEmpty, "no window at launch")
    openFromMenu()
    after(2) {
        check(visibleWindows().count == 1, "the menu item opens the settings window")
        guard let window = visibleWindows().first else { finish() }
        checkSettingsWindow(window)
        window.performClose(nil)
        after(3) {
            check(visibleWindows().isEmpty, "the settings window closed")
            check(true, "the app keeps running")
            finish()
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

let terminationObserver = NotificationCenter.default.addObserver(
    forName: NSApplication.willTerminateNotification,
    object: nil,
    queue: nil
) { _ in
    check(false, "the app keeps running")
    finish()
}

// The app's own menu has to be there before the launch notification reaches
// the app delegate, which registers for it after this observer.
var ownMenu: NSMenu?
let ownMenuObserver = mode != "own" ? nil : NotificationCenter.default.addObserver(
    forName: NSApplication.willFinishLaunchingNotification,
    object: nil,
    queue: nil
) { _ in
    let menu = NSMenu(title: "Own")
    menu.addItem(withTitle: "Own", action: nil, keyEquivalent: "")
    ownMenu = menu
    NSApp.mainMenu = menu
}

after(3) {
    switch mode {
    case "only":
        checkOnlySettings()
    case "removed":
        let menu = appMenu()
        check(settingsIndex(menu) == nil, "no Settings item")
        check(hasQuit(menu), "the app menu has Quit")
        check(visibleWindows().count == 1, "only the main window at launch")
        finish()
    case "own":
        check(ownMenu != nil && NSApp.mainMenu === ownMenu, "the app's own menu is kept")
        check(NSApp.mainMenu?.items.map(\.title) == ["Own"], "nothing is inserted into it")
        check(visibleWindows().count == 1, "only the main window at launch")
        finish()
    default:
        checkSettings()
    }
}

switch mode {
case "only":
    OnlySettingsApp.main()
case "removed":
    RemovedApp.main()
case "first":
    SettingsFirstApp.main()
default:
    SettingsApp.main()
}
