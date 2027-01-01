// When is a searchable view searching, and what does dismissSearch change? Public SwiftUI and AppKit only; prints
// booleans, counts and our own words. Every case runs in its own process with a time limit.
//
// Build: swiftc -parse-as-library search.swift -o search
// Run: search host (our own window with NSHostingController), or the same binary inside an .app bundle: search app
// (WindowGroup). Each first runs a control case and stops with status 3 if there is no window or no search field.
//
// A case is "way/kind:script". Kind "plain" is searchable(text:), "bound" is searchable(text:isPresented:).
// Fields of a line: searching = isSearching as the content reads it, presented = our isPresented, text and field =
// lengths of our text and of the field's string, editing = the field has an editor that is first responder,
// same = the search field is the object we found first, submits = calls of onSubmit(of: .search).
import AppKit
import SwiftUI

@MainActor
final class Model: ObservableObject {
    static let shared = Model()
    @Published var text = ""
    @Published var presented = false
    var searching = false
    var submits = 0
    var dismiss: DismissSearchAction?
    var field: NSSearchField?
    var step = "start"
    var window: NSWindow?
}

let caseName = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ""

func say(_ line: String) {
    print("CASE \(caseName) \(line)")
    fflush(stdout)
}

struct Content: View {
    @ObservedObject var model = Model.shared
    @Environment(\.isSearching) private var isSearching
    @Environment(\.dismissSearch) private var dismissSearch

    var body: some View {
        List(0 ..< 3, id: \.self) { Text("row \($0)") }
            .onAppear { model.dismiss = dismissSearch }
            .onChange(of: isSearching, initial: true) { _, value in
                model.searching = value
                model.dismiss = dismissSearch
                say(": step=\(model.step) event=searching value=\(value ? 1 : 0)")
            }
    }
}

struct Root: View {
    @ObservedObject var model = Model.shared

    var body: some View {
        NavigationStack {
            if caseName.contains("/bound:") {
                Content().searchable(text: $model.text, isPresented: $model.presented)
            } else {
                Content().searchable(text: $model.text)
            }
        }
        .onSubmit(of: .search) { model.submits += 1 }
        .onChange(of: model.presented) { _, value in
            say(": step=\(model.step) event=presented value=\(value ? 1 : 0)")
        }
        .onChange(of: model.text) { _, value in
            say(": step=\(model.step) event=text length=\(value.count)")
        }
        .frame(width: 500, height: 300)
    }
}

// The first view of a class in a tree, by public superview and subviews.
@MainActor
func find<V: NSView>(_ type: V.Type, in view: NSView?) -> V? {
    guard let view else { return nil }
    if let found = view as? V { return found }
    for child in view.subviews {
        if let found = find(type, in: child) { return found }
    }
    return nil
}

// Our own window, or the one the WindowGroup opened.
@MainActor
func appWindow() -> NSWindow? {
    Model.shared.window ?? NSApp.windows.first { $0.isVisible && $0.contentView != nil }
}

@MainActor
func searchField() -> NSSearchField? {
    guard let window = appWindow() else { return nil }
    for item in window.toolbar?.items ?? [] {
        if let item = item as? NSSearchToolbarItem { return item.searchField }
        if let found = find(NSSearchField.self, in: item.view) { return found }
    }
    return find(NSSearchField.self, in: window.contentView?.superview ?? window.contentView)
}

// "toolbar" if the field is outside the content view.
@MainActor
func placeOfField() -> String {
    guard let field = searchField() else { return "none" }
    guard let content = appWindow()?.contentView else { return "toolbar" }
    return field.isDescendant(of: content) ? "content" : "toolbar"
}

@MainActor
func report() {
    let model = Model.shared
    let field = searchField()
    let editor = field?.currentEditor()
    say("= step=\(model.step) searching=\(model.searching ? 1 : 0) presented=\(model.presented ? 1 : 0) "
        + "text=\(model.text.count) field=\(field?.stringValue.count ?? -1) "
        + "editing=\(editor != nil && editor === appWindow()?.firstResponder ? 1 : 0) "
        + "same=\(field != nil && field === model.field ? 1 : 0) submits=\(model.submits)")
}

@MainActor
func perform(_ action: String) {
    let model = Model.shared
    guard let window = appWindow() else { return say(": step=\(action) noWindow=1") }
    let editor = searchField()?.currentEditor() as? NSTextView
    switch action {
    case "focus":
        say(": step=focus accepted=\(window.makeFirstResponder(searchField()) ? 1 : 0)")
    case "type":
        say(": step=type editor=\(editor != nil ? 1 : 0)")
        editor?.insertText("a", replacementRange: NSRange(location: NSNotFound, length: 0))
    case "return":
        editor?.doCommand(by: #selector(NSResponder.insertNewline(_:)))
    case "escape":
        editor?.doCommand(by: #selector(NSResponder.cancelOperation(_:)))
    case "list":
        let table = find(NSTableView.self, in: window.contentView)
        say(": step=list found=\(table != nil ? 1 : 0) accepted=\(window.makeFirstResponder(table) ? 1 : 0)")
    case "dismiss":
        say(": step=dismiss haveAction=\(model.dismiss != nil ? 1 : 0)")
        model.dismiss?()
    case "present":
        model.presented = true
    case "unpresent":
        model.presented = false
    default:
        break
    }
}

@MainActor
func run(_ actions: [String], index: Int) {
    guard index < actions.count else { exit(0) }
    Model.shared.step = actions[index]
    perform(actions[index])
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        MainActor.assumeIsolated {
            report()
            run(actions, index: index + 1)
        }
    }
}

// Waits up to five seconds for the window and its search field, then runs the case.
@MainActor
func start(attempt: Int = 0) {
    let model = Model.shared
    let field = searchField()
    if field == nil, attempt < 20 {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            MainActor.assumeIsolated { start(attempt: attempt + 1) }
        }
        return
    }
    model.field = field
    let window = appWindow()
    let script = String(caseName.split(separator: ":")[1])
    say(": window=\(window != nil ? 1 : 0) field=\(field != nil ? 1 : 0) where=\(placeOfField()) "
        + "toolbarItems=\(window?.toolbar?.items.count ?? -1) key=\(window?.isKeyWindow == true ? 1 : 0)")
    guard let window, let field else { exit(3) }
    if script == "control" {
        say("= accepts=\(window.makeFirstResponder(field) ? 1 : 0) editing=\(field.currentEditor() != nil ? 1 : 0)")
        exit(0)
    }
    report()
    run(script.split(separator: ",").map(String.init), index: 0)
}

final class Delegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            MainActor.assumeIsolated { start() }
        }
    }
}

struct ProbeApp: App {
    @NSApplicationDelegateAdaptor(Delegate.self) private var delegate

    var body: some Scene {
        WindowGroup { Root() }
    }
}

@MainActor
func runInOwnWindow() {
    let application = NSApplication.shared
    application.setActivationPolicy(.regular)
    application.finishLaunching()
    let controller = NSHostingController(rootView: Root())
    controller.sceneBridgingOptions = [.toolbars, .title]
    let window = NSWindow(contentViewController: controller)
    window.setContentSize(NSSize(width: 500, height: 300))
    window.makeKeyAndOrderFront(nil)
    application.activate(ignoringOtherApps: true)
    Model.shared.window = window
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        MainActor.assumeIsolated { start() }
    }
    application.run()
}

let scripts = [
    "focus", "focus,type", "focus,list", "focus,type,list", "focus,type,return", "focus,type,escape",
    "focus,dismiss", "focus,type,dismiss", "focus,type,list,dismiss",
]

// isPresented driven by the app, for "bound" only
let boundScripts = ["present,unpresent", "present,type,dismiss"]

// Runs one case in its own process and returns its status, 0 for success.
func spawn(_ name: String) -> Int32 {
    let child = Process()
    child.executableURL = Bundle.main.executableURL
    child.arguments = [name]
    fflush(stdout)
    do {
        try child.run()
    } catch {
        print("CASE \(name) = notRun=1")
        return -1
    }
    child.waitUntilExit()
    // 14 is the alarm
    if child.terminationReason == .uncaughtSignal {
        print("\nCASE \(name) = signal=\(child.terminationStatus)")
        return -1
    }
    if child.terminationStatus != 0 {
        print("CASE \(name) = status=\(child.terminationStatus)")
    }
    return child.terminationStatus
}

@main
enum Probe {
    @MainActor
    static func main() {
        if caseName.contains(":") {
            alarm(30)
            if caseName.hasPrefix("app/") {
                ProbeApp.main()
            } else {
                runInOwnWindow()
            }
            return
        }
        let way = caseName == "app" ? "app" : "host"
        if spawn("\(way)/bound:control") != 0 {
            print("CASE \(way)/control = missing=1, the other cases are skipped")
            exit(3)
        }
        let cases = ["plain", "bound"].flatMap { kind in scripts.map { "\(way)/\(kind):\($0)" } }
            + boundScripts.map { "\(way)/bound:\($0)" }
        for name in cases {
            _ = spawn(name)
        }
        fflush(stdout)
    }
}
