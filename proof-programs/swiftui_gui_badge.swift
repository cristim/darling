// badge(Int) on list rows: a non-zero count is drawn at the row's trailing edge. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

var setCount: (Int) -> Void = { _ in }
var appearances = 0

struct Rows: View {
    @State private var count = 3

    var body: some View {
        List {
            Text(verbatim: "Queued")
                .frame(height: 30)
                .onAppear { appearances += 1 }
                .badge(count)
            Text(verbatim: "None").frame(height: 30).badge(0)
            Text(verbatim: "Plain").frame(height: 30)
            Divider().accessibilityIdentifier("divider")
        }
        .listStyle(.plain)
        .onAppear { setCount = { count = $0 } }
    }
}

// Read through selectors so that the program does not depend on how the getters are imported.
func read(_ object: NSObject, _ name: String) -> Any? {
    // Darling's header declares perform(_:) as never nil, and the compiler then drops a nil check: call the getter itself.
    typealias Getter = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(type(of: object), selector) else { return nil }
    return unsafeBitCast(method_getImplementation(method), to: Getter.self)(object, selector)?.takeUnretainedValue()
}

func elements(_ object: NSObject) -> [NSAccessibilityElement] {
    (read(object, "accessibilityChildren") as? [Any] ?? [])
        .compactMap { $0 as? NSAccessibilityElement }
        .flatMap { [$0] + elements($0) }
}

func badges(in view: NSView) -> [NSAccessibilityElement] {
    all(in: view).filter { (read($0, "accessibilityLabel") as? String)?.isEmpty == false }
}

func all(in view: NSView) -> [NSAccessibilityElement] {
    elements(view) + view.subviews.flatMap { all(in: $0) }
}

// accessibilityFrame is in screen coordinates.
func screenFrame(_ element: NSAccessibilityElement) -> NSRect {
    typealias Frame = @convention(c) (AnyObject, Selector) -> NSRect
    let selector = NSSelectorFromString("accessibilityFrame")
    return class_getInstanceMethod(type(of: element), selector)
        .map { unsafeBitCast(method_getImplementation($0), to: Frame.self)(element, selector) } ?? .zero
}

let frame = NSRect(x: 40, y: 40, width: 300, height: 160)

// A set, because an outer hosting view may report a nested one's elements too.
func labels(in view: NSView) -> Set<String> {
    Set(badges(in: view).compactMap { read($0, "accessibilityLabel") as? String }.filter { !$0.isEmpty })
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

let app = NSApplication.shared
let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
window.isReleasedWhenClosed = false
window.contentView = NSHostingView(rootView: Rows())
window.makeKeyAndOrderFront(nil)

after(3) {
    guard let content = window.contentView else {
        print("FAIL: no content view")
        exit(1)
    }
    check(labels(in: content) == ["3"], "only the non-zero badge is exposed (\(labels(in: content)))")
    if let badge = badges(in: content).first {
        let right = window.convertToScreen(content.convert(content.bounds, to: nil)).maxX
        let edge = screenFrame(badge).maxX
        print("info: badge ends at \(edge), list at \(right)")
        check(edge > right - 24 && edge <= right + 1, "the badge is at the trailing edge")
    }
    let divider = all(in: content).first { read($0, "accessibilityIdentifier") as? String == "divider" }
    let size = divider.map { screenFrame($0).size } ?? .zero
    print("info: divider \(size)")
    // A vertical divider would be narrow and tall.
    check(size.height > 0 && size.height <= 2 && size.width > 100, "a divider row stays horizontal")
    setCount(0)
    after(1) {
        check(labels(in: content).isEmpty, "a badge set to zero goes away")
        setCount(12)
        after(1) {
            check(labels(in: content) == ["12"], "and comes back with the new count")
            check(appearances == 1, "the row keeps its identity (\(appearances))")
            print(failures == 0 ? "PASS: swiftui_gui_badge" : "FAIL: \(failures) check(s)")
            exit(failures == 0 ? 0 : 1)
        }
    }
}

app.run()
