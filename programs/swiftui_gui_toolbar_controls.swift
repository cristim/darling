// Menu in content and in the toolbar, a disabled Menu, a change of the
// environment alone, ToolbarItem(id:) and a slider with marks.
// Needs a window server. Take a screenshot at "info: screenshot now": each menu
// button has a chevron, and the slider has ticks labelled S, M and L, M a
// quarter of the way along.
import AppKit
@_spi(Private) import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_toolbar_controls" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var addItem: () -> Void = {}
var rename: () -> Void = {}

struct TitleKey: EnvironmentKey {
    static var defaultValue: String { "" }
}

extension EnvironmentValues {
    var menuTitle: String {
        get { self[TitleKey.self] }
        set { self[TitleKey.self] = newValue }
    }
}

struct TitledButton: View {
    @Environment(\.menuTitle) private var title

    var body: some View {
        Button(title) {}
    }
}

// It has no value to change, so only the environment tells two apart.
struct TitledMenu: View {
    var body: some View {
        Menu {
            TitledButton()
        } label: {
            Text("Titled")
        }
    }
}

final class Model: ObservableObject {
    var chosen: [String] = []
}

let model = Model()

struct Chooser: View {
    let place: String
    @EnvironmentObject var model: Model

    var body: some View {
        Button("Choose") {
            model.chosen.append(place)
            print("chosen=\(place)")
        }
    }
}

struct NestedMenu: View {
    let place: String

    var body: some View {
        Menu {
            Menu {
                Chooser(place: place)
            } label: {
                Text("More")
            }
        } label: {
            Text("Menu \(place)")
        }
    }
}

struct Root: View {
    @State private var size = 12.0
    @State private var added = false
    @State private var title = "Before"

    var body: some View {
        VStack(spacing: 20) {
            NestedMenu(place: "content")
            NestedMenu(place: "disabled")
                .disabled(true)
            TitledMenu()
                .environment(\.menuTitle, title)
        }
            .frame(width: 500, height: 300)
            .toolbar {
                if added {
                    ToolbarItem(id: "added", showsByDefault: true) { Text("Added") }
                }
                ToolbarItem(id: "menu", showsByDefault: true) { NestedMenu(place: "toolbar") }
                ToolbarItem(id: "size", showsByDefault: true) {
                    Slider(value: $size, in: 10 ... 18) {
                        Text("Size")
                    } marks: {
                        SliderMark("S", 10)
                        SliderMark("M", 12)
                        SliderMark("L", 18)
                    }
                    .frame(width: 160)
                }
                ToolbarItem(id: "twin", showsByDefault: true) { Text("One") }
                ToolbarItem(id: "twin", showsByDefault: true) { Text("Two") }
                ToolbarItem(id: "hidden", showsByDefault: false) { Text("Hidden") }
            }
            .onChange(of: size) { value in print("value=\(value)") }
            .onAppear {
                addItem = { added = true }
                rename = { title = "After" }
            }
    }
}

struct ControlsApp: App {
    var body: some Scene {
        WindowGroup {
            Root().environmentObject(model)
        }
    }
}

func views(in view: NSView) -> [NSView] {
    [view] + view.subviews.flatMap { views(in: $0) }
}

func anchors(in view: NSView) -> [NSView] {
    views(in: view).filter { String(describing: type(of: $0)).contains("MenuAnchorView") }
}

func window() -> NSWindow {
    guard let window = NSApp.windows.first(where: \.isVisible) else {
        print("FAIL: no window")
        exit(1)
    }
    return window
}

func toolbarItems() -> [NSToolbarItem] {
    window().toolbar?.items().filter { $0.itemIdentifier().rawValue.contains("openswiftui") } ?? []
}

func item(_ id: String) -> NSToolbarItem? {
    toolbarItems().first { $0.itemIdentifier().rawValue.hasSuffix(".id.\(id)") }
}

var tracked: NSMenu?

/// Presses on a menu button and ends the tracking; `tracked` is then the menu
/// that was shown, if one was.
func show(_ anchor: NSView, then body: @escaping () -> Void) {
    guard let window = anchor.window else { finish() }
    let middle = anchor.convert(NSPoint(x: anchor.bounds.midX, y: anchor.bounds.midY), to: nil)
    let event: NSEvent? = NSEvent.mouseEvent(
        with: .leftMouseDown, location: middle, modifierFlags: [],
        timestamp: 1, windowNumber: window.windowNumber, context: nil,
        eventNumber: 1, clickCount: 1, pressure: 1
    )
    let cancel = Timer(timeInterval: 1, repeats: false) { _ in tracked?.cancelTracking() }
    RunLoop.current.add(cancel, forMode: .common)
    RunLoop.current.add(cancel, forMode: .init("NSEventTrackingRunLoopMode"))
    // Outside the dispatch block, so that the main queue is not held by the tracking.
    let press = Timer(timeInterval: 0, repeats: false) { _ in
        tracked = nil
        window.sendEvent(event!)
        after(1, body)
    }
    RunLoop.current.add(press, forMode: .common)
}

func choose(from anchor: NSView, then body: @escaping () -> Void) {
    show(anchor) {
        let submenu = tracked?.items.first?.submenu
        check(submenu != nil, "a click shows a menu with a submenu")
        print("info: menu \(tracked?.items.map(\.title) ?? []) submenu \(submenu?.items.map(\.title) ?? [])")
        if let submenu, !submenu.items.isEmpty {
            submenu.performActionForItem(at: 0)
            after(1, body)
        } else {
            // Empty: see whether a second opening of the same menu fills it.
            show(anchor) {
                let again = tracked?.items.first?.submenu
                print("info: second opening, submenu \(again?.items.map(\.title) ?? [])")
                after(1, body)
            }
        }
    }
}

func checkSlider() {
    let slider = item("size")?.view.map { views(in: $0) }?.compactMap { $0 as? NSSlider }.first
    check(slider != nil, "the toolbar has the slider")
    slider?.doubleValue = 0.75
    _ = slider?.sendAction(slider?.action, to: slider?.target)
    after(1) { finish() }
}

func checkSurvivors() {
    let identifiers = toolbarItems().map { $0.itemIdentifier().rawValue }
    let menuView = item("menu")?.view
    addItem()
    after(2) {
        let now = toolbarItems().map { $0.itemIdentifier().rawValue }
        print("info: items \(now)")
        check(now.count == identifiers.count + 1 && Array(now.dropFirst()) == identifiers, "the remaining items keep their identifiers")
        check(menuView != nil && item("menu")?.view === menuView, "and their views")
        print("info: screenshot now")
        after(5, checkSlider)
    }
}

/// The content's menu buttons from the top down.
func contentAnchors() -> [NSView] {
    let found = window().contentView.map { anchors(in: $0) } ?? []
    return found.sorted { $0.convert(NSPoint.zero, to: nil).y > $1.convert(NSPoint.zero, to: nil).y }
}

func checkEnvironment(_ anchor: NSView, then body: @escaping () -> Void) {
    // Not opened before the change: reading the key would make the menu follow it anyway.
    rename()
    after(1) {
        show(anchor) {
            check(tracked?.items.map(\.title) == ["After"], "the menu sees a change of the environment alone")
            body()
        }
    }
}

func checkMenus() {
    let names = toolbarItems().map { $0.itemIdentifier().rawValue }
    print("info: items \(names)")
    check(item("menu") != nil && item("size") != nil && item("hidden") == nil, "items are named by their ids, the hidden one left out")
    check(names.filter { $0.contains(".id.twin") }.count == 2, "equal ids are two items")
    let content = contentAnchors()
    let toolbar = item("menu")?.view.map { anchors(in: $0) } ?? []
    check(content.count == 3 && toolbar.count == 1, "menu buttons in content and in the toolbar")
    guard content.count == 3, let second = toolbar.first else { finish() }
    choose(from: content[0]) {
        choose(from: second) {
            check(model.chosen == ["content", "toolbar"], "each nested item runs and sees the environment object")
            show(content[1]) {
                check(tracked == nil, "a disabled menu does not open")
                checkEnvironment(content[2], then: checkSurvivors)
            }
        }
    }
}

_ = NotificationCenter.default.addObserver(
    forName: .init("NSMenuDidBeginTrackingNotification"), object: nil, queue: nil
) { note in
    tracked = note.object as? NSMenu
}

DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
    print("FAIL: watchdog")
    exit(1)
}

after(3, checkMenus)

ControlsApp.main()
