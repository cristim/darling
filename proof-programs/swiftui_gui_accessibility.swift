// Each accessibility modifier changes the element the hosting view reports. Needs a window server.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// Read through selectors so that the program does not depend on how the getters are imported.
func read(_ object: NSObject, _ name: String) -> Any? {
    // Darling's header declares perform(_:) as never nil, and the compiler then drops a nil check: call the getter itself.
    typealias Getter = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(type(of: object), selector) else { return nil }
    return unsafeBitCast(method_getImplementation(method), to: Getter.self)(object, selector)?.takeUnretainedValue()
}

func string(_ object: NSObject?, _ name: String) -> String {
    object.flatMap { read($0, name) as? String } ?? "<none>"
}

func children(_ object: NSObject) -> [NSAccessibilityElement] {
    (read(object, "accessibilityChildren") as? [Any] ?? []).compactMap { $0 as? NSAccessibilityElement }
}

// The only element of a hosting view; nil, with a failed check, unless there is exactly one.
func only(_ view: NSView, _ label: String) -> NSAccessibilityElement? {
    let elements = children(view)
    check(elements.count == 1, "\(label): one element")
    return elements.count == 1 ? elements.first : nil
}

func labels(_ element: NSAccessibilityElement?) -> [String]? {
    element.map { children($0).map { string($0, "accessibilityLabel") } }
}

func press(_ element: NSAccessibilityElement?) -> Bool {
    (element as AnyObject?)?.accessibilityPerformPress?() == true
}

func customActions(_ element: NSAccessibilityElement?) -> [NSAccessibilityCustomAction] {
    element.flatMap { read($0, "accessibilityCustomActions") as? [NSAccessibilityCustomAction] } ?? []
}

func perform(_ action: NSAccessibilityCustomAction?) {
    if let action {
        _ = action.handler?(action)
    }
}

var windows: [NSWindow] = []
var performed: [String] = []
let volume = String("Volume")
let reset = String("Reset")

func host<Content: View>(_ content: Content) -> NSView {
    let frame = NSRect(x: 40, y: 40, width: 200, height: 100)
    let window = NSWindow(contentRect: frame, styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    let view = NSHostingView(rootView: content)
    view.frame = NSRect(origin: .zero, size: frame.size)
    window.contentView = view
    window.orderFront(nil)
    view.layoutSubtreeIfNeeded()
    windows.append(window)
    return view
}

var box: some View { Color.red.frame(width: 40, height: 20) }
var pair: some View {
    VStack {
        box.accessibilityLabel("First")
        box.accessibilityLabel("Second")
    }
}

_ = NSApplication.shared

DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
    print("FAIL: watchdog")
    exit(1)
}

DispatchQueue.main.async {
    let plain = host(
        box.accessibilityLabel(volume)
            .accessibilityValue("Half")
            .accessibilityHint(Text(verbatim: "Adjusts loudness"))
            .accessibilityIdentifier("volume")
    )
    let text = host(box.accessibility(label: Text(verbatim: "Old form")))
    let hidden = host(box.accessibilityLabel("Box").accessibilityHidden(true))
    let disabled = host(box.accessibilityLabel(volume, isEnabled: false))
    let contain = host(pair.accessibilityElement(children: .contain).accessibilityLabel("Pair"))
    let container = host(
        VStack {
            box.accessibilityLabel("Child")
            box
        }
        .accessibilityLabel("Group")
    )
    let combine = host(pair.accessibilityElement(children: .combine))
    let silent = host(
        VStack {
            Text(verbatim: "One")
            Text(verbatim: "Two")
        }
        .accessibilityElement(children: .combine)
    )
    let stopped = host(
        VStack {
            pair.accessibilityElement().accessibilityLabel("Inner")
            box.accessibilityLabel("Other")
        }
        .accessibilityElement(children: .combine)
    )
    let ignore = host(pair.accessibilityElement())
    let pressed = host(box.accessibilityLabel("Play").accessibilityAction { performed.append("press") })
    let named = host(
        box.accessibilityLabel("Play")
            .accessibilityValue(Text(verbatim: "On"))
            .accessibilityAction(named: reset) { performed.append("reset") }
    )
    let defaults = host(
        VStack {
            box.accessibilityLabel("First").accessibilityAction { performed.append("first") }
            box.accessibilityLabel("Second").accessibilityAction { performed.append("second") }
        }
        .accessibilityElement(children: .combine)
    )

    let ignoredLabel = host(box.accessibilityLabel("Play").accessibilityElement())
    let lone = host(
        VStack {
            box.accessibilityLabel("Only")
        }
        .accessibilityElement(children: .contain)
    )
    let hiddenChild = host(
        VStack {
            box.accessibilityLabel("Child").accessibilityHidden(true)
        }
        .accessibilityLabel("Group")
    )

    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        let element = only(plain, "chain")
        check(string(element, "accessibilityLabel") == "Volume", "label")
        check(string(element, "accessibilityValue") == "Half", "value")
        check(string(element, "accessibilityHelp") == "Adjusts loudness", "hint")
        check(string(element, "accessibilityIdentifier") == "volume", "identifier")
        check(string(only(text, "old form"), "accessibilityLabel") == "Old form", "accessibility(label:)")
        check(children(hidden).isEmpty, "hidden attachment has no element")
        check(children(disabled).isEmpty, "disabled label has no element")

        let group = only(contain, "contain")
        check(string(group, "accessibilityLabel") == "Pair", "contain: label on the container")
        check(labels(group) == ["First", "Second"], "contain: both children")

        let outer = only(container, "container")
        check(string(outer, "accessibilityLabel") == "Group", "container: own label")
        check(labels(outer) == ["Child"], "container: child kept apart")

        let merged = only(combine, "combine")
        check(string(merged, "accessibilityLabel") == "First, Second", "combine: joined label")
        check(labels(merged) == [], "combine: no children")
        check(children(silent).isEmpty, "combine: bare texts make no element")

        let inner = only(stopped, "combine over ignore")
        check(string(inner, "accessibilityLabel") == "Inner, Other", "combine over ignore: joined label")

        let alone = only(ignore, "ignore")
        check(string(alone, "accessibilityLabel") == "<none>", "ignore: no label")
        check(labels(alone) == [], "ignore: no children")

        let button = only(pressed, "label then action")
        check(string(button, "accessibilityLabel") == "Play", "label then action: label")
        check(press(button), "label then action: press")

        let both = only(named, "named action")
        check(string(both, "accessibilityValue") == "On", "named action: value after label")
        check(customActions(both).map { $0.name ?? "" } == ["Reset"], "named action: listed")
        perform(customActions(both).first)

        let two = only(defaults, "two defaults")
        check(press(two), "two defaults: press")
        check(customActions(two).map { $0.name ?? "" } == ["Second"], "two defaults: second is named")
        perform(customActions(two).first)
        check(performed == ["press", "reset", "first", "second"], "every handler ran")

        let dropped = only(ignoredLabel, "ignore over a label")
        check(string(dropped, "accessibilityLabel") == "<none>", "ignore over a label: label dropped")
        check(labels(dropped) == [], "ignore over a label: no children")

        let single = only(lone, "contain one child")
        check(labels(single) == ["Only"], "contain one child: child kept")

        let visible = only(hiddenChild, "hidden child")
        check(string(visible, "accessibilityLabel") == "Group", "hidden child: stack still labelled")
        check(labels(visible) == [], "hidden child: no children")

        print(failures == 0 ? "PASS: swiftui_gui_accessibility" : "FAIL: \(failures) check(s)")
        exit(failures == 0 ? 0 : 1)
    }
}

NSApplication.shared.run()
