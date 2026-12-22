// TabView with tabItem. Needs a window server. Checks the titles, real clicks on
// the tabs, @State surviving a switch and a parent update (also in a tab from a
// ForEach and in a conditional one with a unary ViewModifier), the toolbar items
// of the shown tab only, and removal of the selected tab.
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
    print(failures == 0 ? "PASS: swiftui_gui_tab_view" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

// What each page last showed, and how to change its state.
var shown: [String: String] = [:]
var increment: [String: () -> Void] = [:]
var setName: (String) -> Void = { _ in }
var removeThird: () -> Void = {}

struct Box: View {
    var body: some View {
        Color.blue.frame(width: 20, height: 20)
    }
}

struct Page: View {
    let page: String
    let name: String
    @State private var count = 0

    var body: some View {
        shown[page] = "\(name) \(count)"
        return Color.gray.onAppear { increment[page] = { count += 1 } }
    }
}

// A modifier whose body is a single view.
struct Unary: ViewModifier {
    func body(content: Content) -> some View {
        ZStack { content }
    }
}

// Each page has its own number of toolbar items, which tells whose are in the window.
struct Root: View {
    @State private var name = "a"
    @State private var hasThird = true
    @State private var hasFifth = true

    var body: some View {
        TabView {
            Page(page: "one", name: name)
                .toolbar { ToolbarItem { Box() } }
                .tabItem { Text("One") }
            Page(page: "two", name: name)
                .toolbar { ToolbarItem { Box() } }
                .toolbar { ToolbarItem { Box() } }
                .tabItem { Label("Two", systemImage: "folder") }
            if hasThird {
                Page(page: "three", name: name)
                    .toolbar { ToolbarItem { Box() } }
                    .toolbar { ToolbarItem { Box() } }
                    .toolbar { ToolbarItem { Box() } }
                    .tabItem { Text("Three") }
            }
            ForEach(["four"], id: \.self) { page in
                Page(page: page, name: name)
                    .tabItem { Text("Four") }
            }
            if hasFifth {
                Page(page: "five", name: name)
                    .modifier(Unary())
                    .tabItem { Text("Five") }
            }
        }
        .frame(width: 600, height: 400)
        .onAppear {
            setName = { name = $0 }
            removeThird = { hasThird = false }
        }
    }
}

struct TabApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

// Read through the getters' implementations: Darling's and Apple's headers import
// them differently, and Darling's declare some as never nil.
func read(_ object: NSObject, _ name: String) -> Any? {
    typealias Getter = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(type(of: object), selector) else { return nil }
    return unsafeBitCast(method_getImplementation(method), to: Getter.self)(object, selector)?.takeUnretainedValue()
}

func title(_ item: Any?) -> String {
    (item as? NSObject).flatMap { read($0, "label") as? String } ?? "<none>"
}

func tabViews(in view: NSView) -> [NSTabView] {
    ((view as? NSTabView).map { [$0] } ?? []) + view.subviews.flatMap { tabViews(in: $0) }
}

var window: NSWindow!
var tabView: NSTabView!

func titles() -> [String] {
    (read(tabView, "tabViewItems") as? [Any] ?? []).map { title($0) }
}

func selected() -> String {
    title(read(tabView, "selectedTabViewItem"))
}

func toolbarCount() -> Int {
    window.toolbar?.items().count ?? 0
}

var eventNumber = 0

func mouseEvent(_ type: NSEvent.EventType, at location: NSPoint) -> NSEvent {
    eventNumber += 1
    let event: NSEvent? = NSEvent.mouseEvent(
        with: type, location: location, modifierFlags: [],
        timestamp: Double(eventNumber), windowNumber: window.windowNumber, context: nil,
        eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1
    )
    guard let event else {
        print("FAIL: no mouse event")
        exit(1)
    }
    return event
}

// The point of a tab, in the tab view's coordinates. The strip is at its top.
func tabPoint(_ name: String) -> NSPoint? {
    typealias ItemAt = @convention(c) (AnyObject, Selector, NSPoint) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString("tabViewItemAtPoint:")
    guard let method = class_getInstanceMethod(type(of: tabView!), selector) else { return nil }
    let itemAt = unsafeBitCast(method_getImplementation(method), to: ItemAt.self)
    for x in stride(from: CGFloat(0), to: tabView.bounds.width, by: 4) {
        let item = itemAt(tabView, selector, NSPoint(x: x, y: 16))?.takeUnretainedValue()
        if let item, title(item) == name {
            return NSPoint(x: x + 6, y: 16)
        }
    }
    return nil
}

/// Presses and releases on a tab, through the window.
func click(_ name: String, then body: @escaping () -> Void) {
    guard let point = tabPoint(name) else {
        check(false, "there is a tab \(name)")
        finish()
    }
    let location = tabView.convert(point, to: nil)
    // Outside the dispatch block, so that the main queue is not held while the tab is pressed.
    let press = Timer(timeInterval: 0, repeats: false) { _ in
        // Queued first: the tab view reads it while it handles the press.
        NSApp.postEvent(mouseEvent(.leftMouseUp, at: location), atStart: false)
        window.sendEvent(mouseEvent(.leftMouseDown, at: location))
    }
    RunLoop.current.add(press, forMode: .common)
    after(2, body)
}

func checkStart() {
    check(titles() == ["One", "Two", "Three", "Four", "Five"], "the tabs have their titles \(titles())")
    check(selected() == "One" && shown["one"] == "a 0", "the first tab is shown")
    check(toolbarCount() == 1, "only the first tab's toolbar item is in the window (\(toolbarCount()))")
    increment["one"]?()
    after(1) {
        check(shown["one"] == "a 1", "the page follows its state")
        checkSwitch()
    }
}

func checkSwitch() {
    click("Two") {
        check(selected() == "Two" && shown["two"] == "a 0", "a click shows the second tab")
        check(toolbarCount() == 2, "the toolbar has the second tab's items only (\(toolbarCount()))")
        setName("b")
        after(1) {
            check(shown["two"] == "b 0", "the shown tab follows the parent")
            click("One") {
                increment["one"]?()
                after(1) {
                    check(shown["one"] == "b 2", "state survives switching tabs (\(shown["one"] ?? "-"))")
                    check(toolbarCount() == 1, "the toolbar has the first tab's item again (\(toolbarCount()))")
                    checkRemoval()
                }
            }
        }
    }
}

func checkRemoval() {
    click("Three") {
        check(selected() == "Three" && toolbarCount() == 3, "the third tab is shown (\(toolbarCount()))")
        removeThird()
        after(2) {
            check(titles() == ["One", "Two", "Four", "Five"], "the third tab is gone \(titles())")
            check(selected() == "One", "the first tab is selected (\(selected()))")
            check(toolbarCount() == 1, "its toolbar item replaces the removed tab's (\(toolbarCount()))")
            click("Two") {
                check(selected() == "Two" && toolbarCount() == 2, "tabs still switch (\(toolbarCount()))")
                checkUpdate("Four", page: "four", from: "b", to: "c") {
                    checkUpdate("Five", page: "five", from: "c", to: "d") { finish() }
                }
            }
        }
    }
}

// State changed in a tab is kept when the parent then updates the page.
func checkUpdate(_ tab: String, page: String, from: String, to: String, then body: @escaping () -> Void) {
    click(tab) {
        check(selected() == tab && shown[page] == "\(from) 0", "a click shows the tab \(tab)")
        increment[page]?()
        after(1) {
            setName(to)
            after(1) {
                check(shown[page] == "\(to) 1", "state in \(tab) survives a parent update (\(shown[page] ?? "-"))")
                body()
            }
        }
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

after(3) {
    guard let first = NSApp.windows.first(where: \.isVisible), let content = first.contentView else {
        print("FAIL: no window")
        exit(1)
    }
    window = first
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        guard let found = tabViews(in: content).first else {
            print("FAIL: no tab view")
            exit(1)
        }
        tabView = found
        checkStart()
    }
}

TabApp.main()
