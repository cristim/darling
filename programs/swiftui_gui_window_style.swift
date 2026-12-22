// Window styles, level and background drag. Needs a window server with a real
// pointer (the drags warp it). Run once per mode:
//   (no argument)  floating, unified toolbar without a title, moves by its
//                  background: a button still clicks and does not move it
//   hidden         hidden title bar, no background drag: a button in the title
//                  bar strip clicks, the rest of the strip moves the window
// The window group title is not checked: no public initializer on this branch
// sets one.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

let mode = CommandLine.arguments.dropFirst().first ?? "drag"

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_window_style" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var clicks = 0

// A button and, beside it, content that has no gesture. Each fills half of the window,
// whatever its size, so that the points below hit them.
struct Halves: View {
    let buttonFirst: Bool

    var button: some View {
        Button(action: { clicks += 1 }) {
            Color.red.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            if buttonFirst {
                button
                Color.green.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Color.green.frame(maxWidth: .infinity, maxHeight: .infinity)
                button
            }
        }
    }
}

struct DragApp: App {
    var body: some Scene {
        WindowGroup {
            Halves(buttonFirst: true)
        }
        .windowToolbarStyle(.unified(showsTitle: false))
        .windowLevel(.floating)
        .windowBackgroundDragBehavior(.enabled)
    }
}

// The button is on the right, clear of the window buttons.
struct HiddenApp: App {
    var body: some Scene {
        WindowGroup {
            // Under the title bar too, where the points of this mode are.
            Halves(buttonFirst: false).ignoresSafeArea()
        }
        .windowStyle(.hiddenTitleBar)
    }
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

// Queued, so that a window drag that wrongly starts finds the release and returns.
func click(_ window: NSWindow, at location: NSPoint) {
    NSApp.postEvent(mouseEvent(.leftMouseDown, at: location, in: window), atStart: false)
    NSApp.postEvent(mouseEvent(.leftMouseUp, at: location, in: window), atStart: false)
}

/// The position CGWarpMouseCursorPosition takes: from the top left of the primary screen.
func warpPointer(to point: NSPoint) {
    let height = NSScreen.screens.first?.frame.height ?? 0
    _ = CGWarpMouseCursorPosition(CGPoint(x: point.x, y: height - point.y))
}

/// Presses at `location`, moves the pointer 60 right and 40 down, and releases.
/// A window drag follows the pointer, not the events, so the pointer moves too.
func drag(_ window: NSWindow, at location: NSPoint, then body: @escaping (_ dx: CGFloat, _ dy: CGFloat) -> Void) {
    let origin = window.frame.origin
    let start = NSPoint(x: origin.x + location.x, y: origin.y + location.y)
    let end = NSPoint(x: location.x + 60, y: location.y - 40)
    warpPointer(to: start)
    after(0.5) {
        // Timers in common modes also fire inside the drag's own event loop,
        // which keeps sendEvent from returning until the release.
        let move = Timer(timeInterval: 0.5, repeats: false) { _ in
            warpPointer(to: NSPoint(x: start.x + 60, y: start.y - 40))
            NSApp.postEvent(mouseEvent(.leftMouseDragged, at: end, in: window), atStart: false)
        }
        let release = Timer(timeInterval: 1, repeats: false) { _ in
            NSApp.postEvent(mouseEvent(.leftMouseUp, at: end, in: window), atStart: false)
        }
        RunLoop.current.add(move, forMode: .common)
        RunLoop.current.add(release, forMode: .common)
        // Outside the dispatch block, so that the main queue is not held by the drag.
        let press = Timer(timeInterval: 0, repeats: false) { _ in
            window.sendEvent(mouseEvent(.leftMouseDown, at: location, in: window))
        }
        RunLoop.current.add(press, forMode: .common)
        after(2) {
            body(window.frame.origin.x - origin.x, window.frame.origin.y - origin.y)
        }
    }
}

func checkPressesOnButton(_ window: NSWindow, at point: NSPoint, then body: @escaping () -> Void) {
    let origin = window.frame.origin
    click(window, at: point)
    after(1) {
        check(clicks == 1, "the button was clicked (\(clicks))")
        check(window.frame.origin == origin, "clicking the button does not move the window")
        drag(window, at: point) { dx, dy in
            print("info: drag on the button moved the window by \(dx), \(dy)")
            check(dx == 0 && dy == 0, "a drag on the button does not move the window")
            body()
        }
    }
}

func checkDragMovesWindow(_ window: NSWindow, at point: NSPoint, _ label: String) {
    drag(window, at: point) { dx, dy in
        print("info: drag moved the window by \(dx), \(dy)")
        check(abs(dx - 60) <= 2 && abs(dy + 40) <= 2, label)
        finish()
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
    let size = window.contentView?.frame.size ?? .zero
    let mask = window.styleMask
    print("info: level \(window.level.rawValue), style mask \(mask.rawValue)")
    print("info: content \(size), frame \(window.frame.size), movable by background \(window.isMovableByWindowBackground)")
    after(1) {
        if mode == "hidden" {
            check(mask.contains(.fullSizeContentView), "the content view covers the title bar")
            check(window.titlebarAppearsTransparent, "the title bar is transparent")
            check(window.titleVisibility == .hidden, "the title is hidden")
            check(!window.isMovableByWindowBackground, "the window does not move by its background")
            let strip = window.frame.height - 6
            checkPressesOnButton(window, at: NSPoint(x: size.width * 3 / 4, y: strip)) {
                checkDragMovesWindow(window, at: NSPoint(x: size.width / 4, y: strip), "a drag in the title bar strip moves the window")
            }
        } else {
            check(window.level.rawValue == 3, "the window floats")
            check(window.isMovableByWindowBackground, "the window moves by its background")
            check(window.toolbarStyle == .unified, "the toolbar style is unified")
            check(window.titleVisibility == .hidden, "the title is hidden")
            checkPressesOnButton(window, at: NSPoint(x: size.width / 4, y: size.height / 2)) {
                checkDragMovesWindow(window, at: NSPoint(x: size.width * 3 / 4, y: size.height / 2), "a drag on the background moves the window")
            }
        }
    }
}

if mode == "hidden" {
    HiddenApp.main()
} else {
    DragApp.main()
}
