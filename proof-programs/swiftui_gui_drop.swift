// onDrop(of:delegate:). Needs a window server, and darling-foundation #379 or later for NSItemProvider.
// No other application drags here: the program calls the drop target's destination methods itself, with a
// dragging info object of its own.
import AppKit
import SwiftUI
import UniformTypeIdentifiers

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
    print(failures == 0 ? "PASS: swiftui_gui_drop" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

var calls: [String] = []

/// Checks the delegate calls since the last check.
func checkCalls(_ expected: [String], _ label: String) {
    check(calls == expected, "\(label): \(calls.joined(separator: ", "))")
    calls = []
}

final class Target: DropDelegate {
    let name: String
    var isValid = true
    var proposals: [DropProposal?] = []
    var performed: (DropInfo) -> Void = { _ in }

    init(_ name: String) {
        self.name = name
    }

    func validateDrop(info: DropInfo) -> Bool {
        calls.append("validate \(name)")
        return isValid
    }

    func performDrop(info: DropInfo) -> Bool {
        performed(info)
        return true
    }

    func dropEntered(info: DropInfo) {
        calls.append("entered \(name)")
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        calls.append("updated \(name) x=\(Int(info.location.x.rounded())) y=\(Int(info.location.y.rounded()))")
        return proposals.isEmpty ? nil : proposals.removeFirst()
    }

    func dropExited(info: DropInfo) {
        calls.append("exited \(name)")
    }
}

let targetA = Target("A")
let targetB = Target("B")

struct Root: View {
    var body: some View {
        HStack(spacing: 0) {
            Color.red.frame(width: 200, height: 200)
                .onDrop(of: [.fileURL], delegate: targetA)
            Color.blue.frame(width: 200, height: 200)
                .onDrop(of: [.pdf], delegate: targetB)
        }
    }
}

struct DropApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

/// What the destination methods read, under the selectors Darling's AppKit declares.
final class Drag: NSObject {
    let pasteboard = NSPasteboard.withUniqueName()
    var point = NSPoint.zero

    @objc func draggingPasteboard() -> NSPasteboard { pasteboard }
    @objc func draggingLocation() -> NSPoint { point }
    // Copy and move.
    var mask: UInt = 1 | 16
    @objc func draggingSourceOperationMask() -> UInt { mask }
}

let drag = Drag()

func implementation<Function>(_ name: String, of object: AnyObject, as type: Function.Type) -> (Function, Selector) {
    let selector = NSSelectorFromString(name)
    guard let method = class_getInstanceMethod(Swift.type(of: object), selector) else {
        print("FAIL: no method \(name)")
        exit(1)
    }
    return (unsafeBitCast(method_getImplementation(method), to: type), selector)
}

func offer(_ name: String, to view: NSView) -> UInt {
    let (call, selector) = implementation(name, of: view, as: (@convention(c) (AnyObject, Selector, AnyObject) -> UInt).self)
    return call(view, selector, drag)
}

func tell(_ name: String, to view: NSView) {
    let (call, selector) = implementation(name, of: view, as: (@convention(c) (AnyObject, Selector, AnyObject) -> Void).self)
    call(view, selector, drag)
}

func drop(on view: NSView) -> Bool {
    let (call, selector) = implementation("performDragOperation:", of: view,
                                          as: (@convention(c) (AnyObject, Selector, AnyObject) -> ObjCBool).self)
    return call(view, selector, drag).boolValue
}

/// The view AppKit would send the drag to.
func receiver(in window: NSWindow) -> AnyObject? {
    let (call, selector) = implementation("_receiverForDragSession:", of: window,
                                          as: (@convention(c) (AnyObject, Selector, AnyObject) -> Unmanaged<AnyObject>?).self)
    return call(window, selector, drag)?.takeUnretainedValue()
}

func targets(in view: NSView) -> [NSView] {
    let types = view.registeredDraggedTypes.map { "\($0)" }
    let own: [NSView] = types.contains("public.file-url") ? [view] : []
    return own + view.subviews.flatMap { targets(in: $0) }
}

/// The window point 30 from the left and 40 from the top of the view.
func corner(of view: NSView) -> NSPoint {
    guard let superview = view.superview else { finish() }
    let frame = superview.convert(view.frame, to: nil)
    return NSPoint(x: frame.minX + 30, y: frame.maxY - 40)
}

func run(_ window: NSWindow, _ a: NSView, _ b: NSView) {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let file = directory.appendingPathComponent("a.txt")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("dropped contents".utf8).write(to: file)
    } catch {
        print("FAIL: \(error)")
        exit(1)
    }
    let item = NSPasteboardItem()
    item.setString(file.absoluteString, forType: NSPasteboard.PasteboardType(rawValue: "public.file-url"))
    drag.pasteboard.clearContents()
    drag.pasteboard.writeObjects([item])
    drag.point = corner(of: a)

    check(receiver(in: window) === a, "AppKit finds A's drop target")
    let entry = ["validate A", "entered A", "updated A x=30 y=40"]
    let update = ["updated A x=30 y=40"]

    var operation = offer("draggingEntered:", to: a)
    check(operation == 1, "no proposal is a copy (\(operation))")
    checkCalls(entry, "entry")
    targetA.proposals = [DropProposal(operation: .move), nil]
    operation = offer("draggingUpdated:", to: a)
    check(operation == 16, "a move proposal (\(operation))")
    operation = offer("draggingUpdated:", to: a)
    check(operation == 16, "nil keeps the move proposal (\(operation))")
    checkCalls(update + update, "moves")
    tell("draggingExited:", to: a)
    checkCalls(["exited A"], "leave")

    _ = offer("draggingEntered:", to: a)
    checkCalls(entry, "second entry")
    targetA.proposals = [DropProposal(operation: .forbidden)]
    operation = offer("draggingUpdated:", to: a)
    check(operation == 0, "forbidden is no operation (\(operation))")
    // Refused at release, AppKit sends neither draggingExited: nor performDragOperation:.
    tell("draggingEnded:", to: a)
    checkCalls(update + ["exited A"], "refused release")

    // A source that only allows copying refuses a move proposal.
    drag.mask = 1
    targetA.proposals = [DropProposal(operation: .move)]
    operation = offer("draggingEntered:", to: a)
    check(operation == 0, "a move from a copy-only source (\(operation))")
    tell("draggingEnded:", to: a)
    checkCalls(entry + ["exited A"], "copy-only source")
    drag.mask = 1 | 16

    targetA.isValid = false
    operation = offer("draggingEntered:", to: a)
    check(operation == 0 && offer("draggingUpdated:", to: a) == 0, "an invalid drag has no operation")
    tell("draggingEnded:", to: a)
    checkCalls(["validate A"], "invalid drag")
    targetA.isValid = true

    drag.point = corner(of: b)
    check(receiver(in: window) === b, "AppKit finds B's drop target")
    operation = offer("draggingEntered:", to: b)
    check(operation == 0, "a text file is not a PDF (\(operation))")
    tell("draggingEnded:", to: b)
    checkCalls([], "B")

    drag.point = corner(of: a)
    var providers: [NSItemProvider] = []
    var urlProviders: [NSItemProvider] = []
    targetA.performed = { info in
        let urls = info.itemProviders(for: [.fileURL])
        urlProviders = urls
        providers = info.itemProviders(for: [.plainText])
        calls.append("perform A items=\(urls.count) name=\(urls.first?.suggestedName ?? "none")")
    }
    _ = offer("draggingEntered:", to: a)
    check(drop(on: a), "the drop is performed")
    tell("draggingEnded:", to: a)
    checkCalls(entry + ["perform A items=1 name=a.txt"], "drop")

    // The providers were read during the drop.
    drag.pasteboard.clearContents()
    guard let provider = providers.first, let urlProvider = urlProviders.first else {
        check(false, "a provider for plain text and one for the URL")
        finish()
    }
    check(provider.hasItemConformingToTypeIdentifier("public.plain-text"), "the file's type is declared")
    load(provider, "public.plain-text") { data in
        let text = String(decoding: data, as: UTF8.self)
        check(text == "dropped contents", "it loads the file (\(text))")
        load(urlProvider, "public.file-url") { data in
            let url = URL(dataRepresentation: data, relativeTo: nil)
            check(url?.path == file.path, "public.file-url is the file's URL (\(url?.lastPathComponent ?? "none"))")
            try? FileManager.default.removeItem(at: directory)
            finish()
        }
    }
}

func load(_ provider: NSItemProvider, _ type: String, then body: @escaping (Data) -> Void) {
    _ = provider.loadDataRepresentation(forTypeIdentifier: type) { data, error in
        DispatchQueue.main.async {
            guard let data else {
                check(false, "\(type) loads (\(String(describing: error)))")
                finish()
            }
            body(data)
        }
    }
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
    let views = targets(in: content).sorted { corner(of: $0).x < corner(of: $1).x }
    check(views.count == 2, "two drop targets (\(views.count))")
    guard views.count == 2 else { finish() }
    run(window, views[0], views[1])
}

DropApp.main()
