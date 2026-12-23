// inspector(isPresented:content:) and inspectorColumnWidth. Needs a window server.
// Run once per mode:
//   (no argument)  starts closed, follows the binding, gets its width when first
//                  opened, a real drag resizes and then closes it, and a closed
//                  inspector has no toolbar item
//   nested         an inspector in an inspector keeps its width to itself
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

let mode = CommandLine.arguments.dropFirst().first ?? "inspector"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_inspector" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var writes: [Bool] = []
var contentValue = ""
var setName: (String) -> Void = { _ in }
var setPresented: (Bool) -> Void = { _ in }

struct Content: View {
    let name: String

    var body: some View {
        contentValue = name
        return Color.gray
    }
}

struct Root: View {
    @State private var name = "a"
    @State private var presented = false

    var body: some View {
        Content(name: name)
            .inspector(isPresented: Binding(
                get: { presented },
                set: { writes.append($0); presented = $0 }
            )) {
                Color.blue
                    .inspectorColumnWidth(min: 200, ideal: 300, max: 400)
                    .toolbar {
                        ToolbarItem { Color.green.frame(width: 20, height: 20) }
                    }
            }
            .frame(width: 700, height: 400)
            .onAppear {
                setName = { name = $0 }
                setPresented = { presented = $0 }
            }
    }
}

struct NestedRoot: View {
    var body: some View {
        Color.gray
            .inspector(isPresented: .constant(true)) {
                Color.blue
                    .inspector(isPresented: .constant(true)) {
                        Color.green.inspectorColumnWidth(min: 100, ideal: 120)
                    }
            }
            .frame(width: 700, height: 400)
    }
}

struct InspectorApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

struct NestedApp: App {
    var body: some Scene {
        WindowGroup {
            NestedRoot()
        }
    }
}

// The outer split view comes first.
func splitViews(in view: NSView) -> [NSSplitView] {
    ((view as? NSSplitView).map { [$0] } ?? []) + view.subviews.flatMap { splitViews(in: $0) }
}

func inspectorWidth(_ splitView: NSSplitView) -> CGFloat {
    splitView.arrangedSubviews[1].frame.width
}

func isClosed(_ splitView: NSSplitView) -> Bool {
    splitView.isSubviewCollapsed(splitView.arrangedSubviews[1])
}

// Read through the getter: a window without a toolbar answers nil, whatever the header says.
func toolbarItemCount(_ window: NSWindow) -> Int {
    typealias Getter = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString("toolbar")
    guard let method = class_getInstanceMethod(type(of: window), selector) else { return 0 }
    let value = unsafeBitCast(method_getImplementation(method), to: Getter.self)(window, selector)?.takeUnretainedValue()
    return (value as? NSToolbar)?.items().count ?? 0
}

func near(_ a: CGFloat, _ b: CGFloat) -> Bool {
    abs(a - b) <= 2
}

var eventNumber = 0
var eventTime = 0.0

func mouseEvent(_ type: NSEvent.EventType, at location: NSPoint, in window: NSWindow) -> NSEvent {
    eventNumber += 1
    eventTime += 1
    let event: NSEvent? = NSEvent.mouseEvent(
        with: type, location: location, modifierFlags: [],
        timestamp: eventTime, windowNumber: window.windowNumber, context: nil,
        eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1
    )
    guard let event else {
        print("FAIL: no mouse event")
        exit(1)
    }
    return event
}

/// Prints what takes a press at `start`, found the way NSWindow.sendEvent does it.
func printHitTest(_ window: NSWindow, _ splitView: NSSplitView, at start: NSPoint) {
    let hit: NSView? = window.contentView?.superview?.hitTest(start)
    let target = hit.map { String(describing: type(of: $0)) } ?? "nil"
    print("info: press at \(start): key window \(window.isKeyWindow), hit \(target), split view \(type(of: splitView)) \(splitView.frame)")
}

/// Presses on the divider, moves to `position` in the split view and releases, through the window.
func dragDivider(_ splitView: NSSplitView, to position: CGFloat, then body: @escaping () -> Void) {
    guard let window = splitView.window else { finish() }
    let middle = splitView.bounds.height / 2
    let start = splitView.convert(NSPoint(x: splitView.arrangedSubviews[0].frame.width, y: middle), to: nil)
    let end = splitView.convert(NSPoint(x: position, y: middle), to: nil)
    // Outside the dispatch block, so that the main queue is not held by the drag.
    let press = Timer(timeInterval: 0, repeats: false) { _ in
        printHitTest(window, splitView, at: start)
        // Queued first: the split view reads them while it handles the press.
        NSApp.postEvent(mouseEvent(.leftMouseDragged, at: end, in: window), atStart: false)
        NSApp.postEvent(mouseEvent(.leftMouseUp, at: end, in: window), atStart: false)
        window.sendEvent(mouseEvent(.leftMouseDown, at: start, in: window))
    }
    RunLoop.current.add(press, forMode: .common)
    after(2, body)
}

func checkClosed(_ window: NSWindow, _ splitView: NSSplitView) {
    check(splitView.isVertical && splitView.arrangedSubviews.count == 2, "two panes side by side")
    check(isClosed(splitView), "the inspector starts closed")
    check(contentValue == "a", "the content is shown")
    check(toolbarItemCount(window) == 0, "a closed inspector has no toolbar item (\(toolbarItemCount(window)))")
    check(writes.isEmpty, "starting closed does not write (\(writes.count))")
    setPresented(true)
    after(2) {
        print("info: split view \(splitView.frame.size), inspector \(inspectorWidth(splitView))")
        check(!isClosed(splitView), "true opens the inspector")
        check(near(inspectorWidth(splitView), 300), "it has its ideal width at first open")
        let item = (splitView.delegate as? NSSplitViewController)?.splitViewItems[1]
        check(item.map { $0.minimumThickness == 200 && $0.maximumThickness == 400 } == true, "it has its limits")
        check(toolbarItemCount(window) == 1, "its toolbar item is in the window (\(toolbarItemCount(window)))")
        check(writes.isEmpty, "opening through the binding does not write it (\(writes.count))")
        checkDrag(window, splitView)
    }
}

func checkDrag(_ window: NSWindow, _ splitView: NSSplitView) {
    dragDivider(splitView, to: splitView.bounds.width - 251) {
        print("info: inspector after drag \(inspectorWidth(splitView))")
        check(near(inspectorWidth(splitView), 250), "a drag moves the divider")
        check(writes.isEmpty, "a drag that leaves the inspector open does not write")
        setName("b")
        after(2) {
            check(contentValue == "b" && near(inspectorWidth(splitView), 250), "the dragged width survives an update")
            dragDivider(splitView, to: splitView.bounds.width - 5) {
                check(isClosed(splitView), "dragging past half the minimum closes the inspector")
                check(writes == [false], "the drag writes false once (\(writes))")
                check(toolbarItemCount(window) == 0, "the toolbar item left (\(toolbarItemCount(window)))")
                checkReopen(window, splitView)
            }
        }
    }
}

func checkReopen(_ window: NSWindow, _ splitView: NSSplitView) {
    setPresented(true)
    after(2) {
        check(!isClosed(splitView), "true opens it again")
        check(toolbarItemCount(window) == 1, "the toolbar item is back (\(toolbarItemCount(window)))")
        setPresented(false)
        after(2) {
            check(isClosed(splitView), "false closes it")
            check(toolbarItemCount(window) == 0, "closing removes the toolbar item (\(toolbarItemCount(window)))")
            check(writes == [false], "the binding was written only by the drag (\(writes))")
            finish()
        }
    }
}

func checkNested(_ views: [NSSplitView]) {
    check(views.count == 2, "two split views (\(views.count))")
    guard views.count == 2 else { finish() }
    print("info: outer inspector \(inspectorWidth(views[0])), inner inspector \(inspectorWidth(views[1]))")
    check(near(inspectorWidth(views[1]), 120), "the inner inspector has its width")
    check(near(inspectorWidth(views[0]), 270), "the outer inspector keeps the default width")
    finish()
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
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        let views = splitViews(in: content)
        guard let splitView = views.first else {
            print("FAIL: no split view")
            exit(1)
        }
        if mode == "nested" {
            checkNested(views)
        } else {
            checkClosed(window, splitView)
        }
    }
}

if mode == "nested" {
    NestedApp.main()
} else {
    InspectorApp.main()
}
