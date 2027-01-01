// Sizes and positions of controls in a window's toolbar, and of the same views in a plain hosting view.
// Public SwiftUI and AppKit API on our own views and words; prints numbers, yes or no, and public class names.
// Frames are x,y,width,height with y down from the top of the window (or of the hosting view).
import AppKit
import SwiftUI

@MainActor var seen: [String: CGRect] = [:]

@MainActor func note(_ tag: String, _ frame: CGRect) -> Bool { seen[tag] = frame; return true }

extension View {
    /// Keeps the last global frame of this view under a name.
    func seen(as tag: String) -> some View {
        background(GeometryReader { proxy in
            let _ = MainActor.assumeIsolated { note(tag, proxy.frame(in: .global)) }
            Color.clear
        })
    }
}

func n(_ value: CGFloat) -> String {
    value.isFinite && abs(value) < 100_000 ? String(format: "%g", (Double(value) * 100).rounded() / 100) : "big"
}
func f(_ rect: CGRect) -> String { "\(n(rect.minX)),\(n(rect.minY)),\(n(rect.width)),\(n(rect.height))" }
func s(_ size: CGSize) -> String { "\(n(size.width))x\(n(size.height))" }

@MainActor func pump(_ seconds: TimeInterval) {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        #if DARLING
        let event = NSApp.nextEvent(matchingMask: -1, until: Date(timeIntervalSinceNow: 0.02), inMode: .default, dequeue: true)
        #else
        let event = NSApp.nextEvent(matching: .any, until: Date(timeIntervalSinceNow: 0.02), inMode: .default, dequeue: true)
        #endif
        if let event { NSApp.sendEvent(event) }
    }
}

@MainActor func below(_ view: NSView) -> [NSView] { view.subviews.flatMap { [$0] + below($0) } }

@MainActor func kind(_ view: NSView) -> String? {
    if view is NSSegmentedControl { return "segmented" }
    if view is NSPopUpButton { return "popup" }
    if view is NSButton { return "button" }
    if view is NSTextField { return "text" }
    if view is NSControl { return "control" }
    return nil
}

/// A view's frame with y down from the top of its window.
@MainActor func inWindow(_ view: NSView, _ window: NSWindow) -> CGRect {
    var rect = view.convert(view.bounds, to: nil)
    rect.origin.y = window.frame.height - rect.maxY
    return rect
}

@MainActor func printSeen(_ head: String) {
    for (tag, frame) in seen.sorted(by: { $0.key < $1.key }) { print("\(head) seen=\(tag) global=\(f(frame))") }
}

// MARK: - The contents

struct Icon: View {
    var name = "info.circle"
    var body: some View { Image(systemName: name) }
}

struct Press: View {
    var tag = "button"
    var body: some View { Button(action: {}) { Icon().seen(as: tag + ".icon") }.seen(as: tag) }
}

struct Pulldown: View {
    var body: some View {
        Menu { Button("our entry") {} } label: { Icon(name: "circle").seen(as: "menu.icon") }.seen(as: "menu")
    }
}

enum Title: String, CaseIterable { case word, empty, none, hidden, visible }

struct Choice: View {
    let title: Title
    @State var value = 1
    @ViewBuilder var options: some View {
        Icon(name: "square").tag(1)
        Icon(name: "circle").tag(2)
        Icon(name: "triangle").tag(3)
    }
    var body: some View {
        Group {
            switch title {
            case .word: Picker(selection: $value) { options } label: { Text("our label").seen(as: "picker.label") }
            case .empty: Picker(selection: $value) { options } label: { Text("").seen(as: "picker.label") }
            case .none: Picker(selection: $value) { options } label: { EmptyView() }
            case .visible:
                if #available(macOS 15.0, *) {
                    Picker(selection: $value) { options } label: { Text("our label").seen(as: "picker.label") }.labelsVisibility(.visible)
                }
            case .hidden:
                Picker(selection: $value) { options } label: { Text("our label").seen(as: "picker.label") }.labelsHidden()
            }
        }
        .pickerStyle(.segmented)
        .seen(as: "picker")
    }
}

struct Maybe: View {
    @State var shown = false
    var body: some View { if shown { Press(tag: "hiddenbutton") } else { Press() } }
}

enum Case: String, CaseIterable {
    case button, menu, pickerWord, pickerEmpty, pickerNone, pickerHidden, pickerVisible
    case ifElse, ifFalse, emptyView, anyEmpty, emptyText, zeroColor, spacer, twoButtons

    @MainActor @ViewBuilder var content: some View {
        switch self {
        case .button: Press()
        case .menu: Pulldown()
        case .pickerWord: Choice(title: .word)
        case .pickerEmpty: Choice(title: .empty)
        case .pickerNone: Choice(title: .none)
        case .pickerHidden: Choice(title: .hidden)
        case .pickerVisible: Choice(title: .visible)
        case .ifElse: Maybe()
        default: EmptyView()
        }
    }
}

// The siblings stand directly in the item's builder, as an app writes them.
struct Bar: View {
    let which: Case
    let off = false
    var body: some View {
        let page = Color.gray.frame(width: 900, height: 200)
        switch which {
        case .ifFalse: page.toolbar { ToolbarItem { Press(); if off { Press(tag: "second") } } }
        case .emptyView: page.toolbar { ToolbarItem { Press(); EmptyView() } }
        case .anyEmpty: page.toolbar { ToolbarItem { Press(); AnyView(EmptyView()) } }
        case .emptyText: page.toolbar { ToolbarItem { Press(); Text("").seen(as: "second") } }
        case .zeroColor: page.toolbar { ToolbarItem { Press(); Color.clear.frame(width: 0, height: 0).seen(as: "second") } }
        case .spacer: page.toolbar { ToolbarItem { Press(); Spacer().seen(as: "second") } }
        case .twoButtons: page.toolbar { ToolbarItem { Press(); Press(tag: "second") } }
        default: page.toolbar { ToolbarItem { which.content } }
        }
    }
}

struct GroupBar: View {
    var body: some View {
        Color.gray.frame(width: 900, height: 200).toolbar { ToolbarItemGroup { Press(); Press(tag: "second") } }
    }
}

// Items that hold nothing, between two that do.
struct EmptyItems: View {
    let kind: Int
    let off = false
    var body: some View {
        let page = Color.gray.frame(width: 900, height: 200)
        switch kind {
        case 0: page.toolbar { ToolbarItem { Press() }; ToolbarItem { Press(tag: "second") } }
        case 1: page.toolbar { ToolbarItem { Press() }; ToolbarItem { EmptyView() }; ToolbarItem { Press(tag: "second") } }
        case 2: page.toolbar { ToolbarItem { Press() }; ToolbarItem { if off { Text("no") } }; ToolbarItem { Press(tag: "second") } }
        default: page.toolbar { ToolbarItem { Press() }; ToolbarItem { Spacer() }; ToolbarItem { Press(tag: "second") } }
        }
    }
}

// Everything in one toolbar: are the controls at one height?
struct Row: View {
    var body: some View {
        Color.gray.frame(width: 900, height: 200).toolbar {
            ToolbarItem { Pulldown() }
            ToolbarItem { Choice(title: .word) }
            ToolbarItem { Press() }
        }
    }
}

// Which of several siblings does an item show, and what becomes of a stack that is higher than its control?
struct Block: View {
    let tag: String
    let width: CGFloat
    var body: some View { Color.blue.frame(width: width, height: 10).seen(as: tag) }
}

struct Pair: View {
    var body: some View { Press(); Press(tag: "second") }
}

enum Order: String, CaseIterable {
    case spacerFirst, zeroFirst, emptyTextFirst, emptyViewFirst, falseFirst, blocks, wordFirst, pairInView, pairInGroup, forEach
    case inHStack, overSpacer, overZero, overBlock
}

struct OrderBar: View {
    let order: Order
    let off = false
    var body: some View {
        let page = Color.gray.frame(width: 900, height: 200)
        switch order {
        case .spacerFirst: page.toolbar { ToolbarItem { Spacer().seen(as: "first"); Press() } }
        case .zeroFirst: page.toolbar { ToolbarItem { Color.clear.frame(width: 0, height: 0).seen(as: "first"); Press() } }
        case .emptyTextFirst: page.toolbar { ToolbarItem { Text("").seen(as: "first"); Press() } }
        case .emptyViewFirst: page.toolbar { ToolbarItem { EmptyView(); Press() } }
        case .falseFirst: page.toolbar { ToolbarItem { if off { Text("no") }; Press() } }
        case .blocks: page.toolbar { ToolbarItem { Block(tag: "first", width: 30); Block(tag: "second", width: 50) } }
        case .wordFirst: page.toolbar { ToolbarItem { Text("our label").seen(as: "first"); Press() } }
        case .pairInView: page.toolbar { ToolbarItem { Pair() } }
        case .pairInGroup: page.toolbar { ToolbarItem { Group { Press(); Press(tag: "second") } } }
        case .forEach: page.toolbar { ToolbarItem { ForEach(0..<2, id: \.self) { Press(tag: "button\($0)") } } }
        case .inHStack: page.toolbar { ToolbarItem { HStack { Press(); Press(tag: "second") } } }
        case .overSpacer: page.toolbar { ToolbarItem { VStack { Press(); Spacer().seen(as: "second") }.seen(as: "stack") } }
        case .overZero:
            page.toolbar { ToolbarItem { VStack { Press(); Color.clear.frame(width: 0, height: 0).seen(as: "second") }.seen(as: "stack") } }
        case .overBlock:
            page.toolbar { ToolbarItem { VStack(spacing: 2) { Block(tag: "first", width: 30); Block(tag: "second", width: 50) }.seen(as: "stack") } }
        }
    }
}

// Views without an item around them, and pickers of other styles with a label.
struct Radio: View {
    @State var value = 1
    var body: some View {
        Picker(selection: $value) {
            Text("one").tag(1)
            Text("two").tag(2)
        } label: { Text("our label").seen(as: "picker.label") }
    }
}

struct OtherBar: View {
    let kind: Int
    var body: some View {
        let page = Color.gray.frame(width: 900, height: 200)
        switch kind {
        case 0: page.toolbar { Press(); Press(tag: "second") }
        case 1: page.toolbar { Press(); Spacer(); Press(tag: "second") }
        case 2: page.toolbar { ToolbarItem { Radio().pickerStyle(.menu).seen(as: "picker") } }
        default: page.toolbar { ToolbarItem { Radio().pickerStyle(.radioGroup).seen(as: "picker") } }
        }
    }
}

// MARK: - Showing them

@MainActor func bar<Content: View>(_ name: String, _ root: Content) {
    seen = [:]
    let window = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 900, height: 200),
                          styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.title = ""
    let host = NSHostingView(rootView: root)
    host.sceneBridgingOptions = [.toolbars]
    window.contentView = host
    window.setContentSize(NSSize(width: 900, height: 200))
    window.makeKeyAndOrderFront(nil)
    pump(0.8)
    let head = "bar=\(name)"
    #if DARLING // a method there
    let items = window.toolbar?.items() ?? []
    #else
    let items = window.toolbar?.items ?? []
    #endif
    print("\(head) items=\(items.count) window=\(s(window.frame.size)) content=\(f(inWindow(host, window)))")
    for (index, item) in items.enumerated() {
        var line = "\(head) item=\(index) group=\(item is NSToolbarItemGroup ? "yes" : "no") menu=\(item is NSMenuToolbarItem ? "yes" : "no")"
        line += " labelLength=\(item.label.count)"
        guard let view = item.view else {
            print(line + " view=none")
            continue
        }
        let parent = view.superview.map { f(inWindow($0, window)) } ?? "none"
        print(line + " view=\(f(inWindow(view, window))) fitting=\(s(view.fittingSize)) intrinsic=\(s(view.intrinsicContentSize)) parent=\(parent)")
        for inner in [view] + below(view) {
            if let kind = kind(inner) { print("\(head) item=\(index) control=\(kind) frame=\(f(inWindow(inner, window)))") }
        }
    }
    printSeen(head)
    window.orderOut(nil)
    window.close()
    pump(0.1)
}

@MainActor func plain<Content: View>(_ name: String, _ root: Content) {
    seen = [:]
    let host = NSHostingView(rootView: root)
    let fitting = host.fittingSize
    let window = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 400, height: 300), styleMask: [.titled], backing: .buffered,
                          defer: false)
    window.isReleasedWhenClosed = false
    let box = NSView(frame: NSRect(x: 0, y: 0, width: 400, height: 300))
    window.contentView = box
    host.frame = NSRect(origin: .zero, size: fitting)
    box.addSubview(host)
    window.makeKeyAndOrderFront(nil)
    pump(0.3)
    print("plain=\(name) fitting=\(s(fitting)) intrinsic=\(s(host.intrinsicContentSize))")
    let top = inWindow(host, window)
    for inner in below(host) {
        if let kind = kind(inner) {
            print("plain=\(name) control=\(kind) frame=\(f(inWindow(inner, window).offsetBy(dx: -top.minX, dy: -top.minY)))")
        }
    }
    // from the top left of the hosting view, whatever the global space of a nested one is
    print("plain=\(name) host=\(f(top))")
    printSeen("plain=\(name)")
    window.orderOut(nil)
    window.close()
    pump(0.05)
}

@MainActor func run() {
    for which in Case.allCases { bar(which.rawValue, Bar(which: which)) }
    bar("group", GroupBar())
    for (kind, name) in ["twoItems", "emptyItem", "falseItem", "spacerItem"].enumerated() { bar(name, EmptyItems(kind: kind)) }
    bar("row", Row())
    for (kind, name) in ["viewsTwo", "viewsSpacer", "menuPicker", "radioPicker"].enumerated() { bar(name, OtherBar(kind: kind)) }
    for order in Order.allCases { bar(order.rawValue, OrderBar(order: order)) }

    for which in Case.allCases.prefix(8) { plain(which.rawValue, which.content.fixedSize()) }
    plain("text", Text("our label").fixedSize())
    plain("emptyText", Text("").fixedSize())
    plain("colorAlone", Color.blue.frame(width: 30, height: 24))
    // Fixed views, so that only the sibling makes a difference.
    let block = Color.blue.frame(width: 30, height: 24).seen(as: "block")
    let off = false
    plain("stack.ifFalse", VStack { block; if off { Text("no") } }.fixedSize())
    plain("stack.emptyView", VStack { block; EmptyView() }.fixedSize())
    plain("stack.anyEmpty", VStack { block; AnyView(EmptyView()) }.fixedSize())
    plain("stack.emptyText", VStack { block; Text("") }.fixedSize())
    plain("stack.zeroColor", VStack { block; Color.clear.frame(width: 0, height: 0) }.fixedSize())
    plain("stack.spacer", VStack { block; Spacer() }.fixedSize())
    plain("stack.two", VStack { block; block }.fixedSize())
    plain("stack.textWord4", VStack(spacing: 4) { Text("our label"); block }.fixedSize())
    plain("stack.textEmpty4", VStack(spacing: 4) { Text(""); block }.fixedSize())
    // Where a picker's label goes in other places.
    for title in Title.allCases {
        plain("form.\(title.rawValue)", Form { Choice(title: title) }.fixedSize())
        plain("grouped.\(title.rawValue)", Form { Choice(title: title) }.formStyle(.grouped).frame(width: 380, height: 120))
        plain("list.\(title.rawValue)", List { Choice(title: title) }.frame(width: 380, height: 120))
    }
}

NSApplication.shared.setActivationPolicy(.regular)
DispatchQueue.main.asyncAfter(deadline: .now() + 240) { print("no end"); exit(3) }
NSApp.finishLaunching()
MainActor.assumeIsolated { run() }
print("end")
exit(0)
