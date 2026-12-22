// Tables without sort order, the three alerts without a message and the
// accessory bar button style. Needs a window server. Clicks a table row and a
// button, then presents each alert, reads its title and presses its button.
import AppKit
import SwiftUI

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func finish() -> Never {
    print(failures == 0 ? "PASS: swiftui_gui_notes_overloads" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

/// Marks where a SwiftUI view is, without taking its clicks.
final class MarkerView: NSView {
    var name = ""
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

struct Marker: NSViewRepresentable {
    let name: String

    func makeNSView(context: Context) -> MarkerView {
        let view = MarkerView(frame: .zero)
        view.name = name
        return view
    }

    func updateNSView(_ view: MarkerView, context: Context) {}
}

struct Row: Identifiable {
    let id: Int
    let name: String
}

let rows = [Row(id: 1, name: "first"), Row(id: 2, name: "second"), Row(id: 3, name: "third")]
let columnTitle = "Name"
let stringTitle = "A String title"

var selected: Int?
var buttonRuns = 0
var alertRuns = 0
var present: ((Int) -> Void)?

struct Root: View {
    @State private var selection: Int?
    @State private var keyAlert = false
    @State private var stringAlert = false
    @State private var textAlert = false

    var body: some View {
        VStack(spacing: 8) {
            Table(rows) {
                TableColumn(columnTitle) { (row: Row) in
                    Text(row.name).background(Marker(name: "plain-\(row.id)"))
                }
            }
            .frame(width: 300, height: 110)
            Table(rows, selection: $selection) {
                TableColumn(columnTitle) { (row: Row) in
                    Text(row.name).frame(width: 150).background(Marker(name: "single-\(row.id)"))
                }
            }
            .frame(width: 300, height: 110)
            .onChange(of: selection) { selected = $0 }
            Button(action: { buttonRuns += 1 }) {
                Text("Accessory").frame(width: 120, height: 24).background(Marker(name: "accessory"))
            }
            .buttonStyle(.accessoryBar)
            Text("key")
                .alert("A key title", isPresented: $keyAlert) { Button("Accept") { alertRuns += 1 } }
            Text("string")
                .alert(stringTitle, isPresented: $stringAlert) { Button("Accept") { alertRuns += 1 } }
            Text("text")
                .alert(Text("A Text title"), isPresented: $textAlert) { Button("Accept") { alertRuns += 1 } }
        }
        .padding()
        .onAppear {
            present = { index in
                if index == 0 { keyAlert = true }
                if index == 1 { stringAlert = true }
                if index == 2 { textAlert = true }
            }
        }
    }
}

struct NotesOverloadsApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func views<T: NSView>(_ type: T.Type, in view: NSView) -> [T] {
    ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { views(type, in: $0) }
}

var eventNumber = 0

/// Presses and releases in the middle of the marked view, through its window.
func click(_ name: String, in content: NSView, modifiers: NSEvent.ModifierFlags = []) {
    guard let window = content.window,
          let marker = views(MarkerView.self, in: content).first(where: { $0.name == name }) else {
        print("FAIL: no marker \(name)")
        exit(1)
    }
    let location = marker.convert(NSPoint(x: marker.bounds.midX, y: marker.bounds.midY), to: nil)
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
        eventNumber += 1
        guard let event = NSEvent.mouseEvent(
            with: type, location: location, modifierFlags: modifiers,
            timestamp: ProcessInfo.processInfo.systemUptime(), windowNumber: window.windowNumber, context: nil,
            eventNumber: eventNumber, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        ) else {
            print("FAIL: no mouse event")
            exit(1)
        }
        window.sendEvent(event)
    }
}

let alertTitles = ["A key title", stringTitle, "A Text title"]

func showAlert(_ index: Int, in window: NSWindow) {
    guard index < alertTitles.count else { finish() }
    present?(index)
    after(2) {
        guard let content = window.attachedSheet?.contentView,
              let button = views(NSButton.self, in: content).first(where: { $0.title == "Accept" }) else {
            print("FAIL: no sheet or button for \(alertTitles[index])")
            exit(1)
        }
        let shown = views(NSTextField.self, in: content).map(\.stringValue)
        check(shown.contains(alertTitles[index]), "the sheet shows \(alertTitles[index])")
        button.performClick(nil)
        after(2) {
            check(alertRuns == index + 1 && window.attachedSheet == nil, "the button runs and dismisses (\(alertRuns))")
            showAlert(index + 1, in: window)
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
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    after(1) {
        let names = views(MarkerView.self, in: content).map(\.name)
        check(names.contains("plain-1") && names.contains("plain-2"), "the table without selection shows its rows")
        click("single-2", in: content)
        after(1) {
            check(selected == 2, "clicking a row selects it (\(selected.map(String.init) ?? "none"))")
            click("single-3", in: content, modifiers: .shift)
            after(1) {
                check(selected == 3, "a Shift click selects the clicked row (\(selected.map(String.init) ?? "none"))")
                click("single-1", in: content, modifiers: .shift)
                after(1) {
                    check(selected == 1, "a second Shift click selects the clicked row (\(selected.map(String.init) ?? "none"))")
                    click("accessory", in: content)
                    after(1) {
                        check(buttonRuns == 1, "the accessory bar button runs its action (\(buttonRuns))")
                        showAlert(0, in: window)
                    }
                }
            }
        }
    }
}

NotesOverloadsApp.main()
