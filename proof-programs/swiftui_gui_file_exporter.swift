// fileExporter with the built-in save panel: export a new file, export to the
// same name again (refused, file unchanged), cancel, and remove the view while
// the panel is open. The program types the path and presses the panel's
// buttons itself. Needs a window server. Take a screenshot at "info: screenshot
// now": a save sheet with "Name" in its name field.
import AppKit
import SwiftUI
import UniformTypeIdentifiers

setvbuf(stdout, nil, _IONBF, 0)

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "PASS:" : "FAIL:", label)
    if !condition { failures += 1 }
}

let folder = "/tmp/swiftui_gui_file_exporter.\(getpid())"
let path = folder + "/export.txt"

func finish() -> Never {
    try? FileManager.default.removeItem(atPath: folder)
    print(failures == 0 ? "PASS: swiftui_gui_file_exporter" : "FAIL: \(failures) check(s)")
    exit(failures == 0 ? 0 : 1)
}

func after(_ seconds: Double, _ body: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: body)
}

struct TextDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }

    var text: String

    init(_ text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        text = ""
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

var present: (String) -> Void = { _ in }
var remove: () -> Void = {}
var presented = false
var results: [Result<URL, Error>] = []

struct Root: View {
    @State private var isPresented = false
    @State private var isShown = true
    @State private var text = ""

    var body: some View {
        VStack {
            Text("A document to export")
            if isShown {
                Color.clear
                    .frame(width: 100, height: 20)
                    .fileExporter(
                        isPresented: $isPresented,
                        document: TextDocument(text),
                        contentType: .plainText,
                        defaultFilename: "Name"
                    ) { results.append($0) }
            }
        }
        .padding()
        .onChange(of: isPresented) { presented = $0 }
        .onAppear {
            present = {
                text = $0
                isPresented = true
            }
            remove = { isShown = false }
        }
    }
}

struct FileExporterApp: App {
    var body: some Scene {
        WindowGroup {
            Root()
        }
    }
}

func contents() -> String? {
    (try? Data(contentsOf: URL(fileURLWithPath: path))).map { String(decoding: $0, as: UTF8.self) }
}

func sheet() -> NSSavePanel? {
    NSApp.windows.compactMap { $0.attachedSheet as? NSSavePanel }.first
}

// Presents the panel with a document holding text, then hands it to body.
func open(_ text: String, _ body: @escaping (NSSavePanel) -> Void) {
    present(text)
    after(3) {
        guard let panel = sheet() else {
            check(false, "the save panel is a sheet (\(text))")
            finish()
        }
        body(panel)
    }
}

func export(_ text: String, _ then: @escaping () -> Void) {
    open(text) { panel in
        panel.nameFieldStringValue = path
        panel.ok(nil)
        after(2, then)
    }
}

func removeTheView() {
    try? FileManager.default.removeItem(atPath: path)
    open("fourth") { panel in
        panel.nameFieldStringValue = path
        remove()
        after(2) {
            check(sheet() == nil, "removing the view ends the sheet")
            check(contents() == nil && results.count == 2, "a removed view writes and reports nothing")
            finish()
        }
    }
}

func cancel() {
    open("third") { panel in
        panel.cancel(nil)
        after(2) {
            check(!presented && sheet() == nil, "cancel closes the panel and resets the binding")
            check(results.count == 2 && contents() == "first", "cancel writes and reports nothing")
            removeTheView()
        }
    }
}

func exportAgain() {
    export("second") {
        var code: Int?
        if results.count == 2, case let .failure(error) = results[1] {
            code = (error as NSError).code
        }
        check(code == 516, "an existing file gives file-exists (\(code ?? 0))")
        check(contents() == "first", "the existing file is unchanged")
        check(!presented, "the binding is reset after the failure")
        cancel()
    }
}

DispatchQueue.global().asyncAfter(deadline: .now() + 60) {
    print("FAIL: watchdog")
    exit(1)
}

after(4) {
    try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: false, attributes: nil)
    open("first") { panel in
        check(panel.nameFieldStringValue == "Name", "the default filename is in the panel")
        print("info: screenshot now")
        after(5) {
            panel.nameFieldStringValue = path
            panel.ok(nil)
            after(2) {
                var saved: String?
                if results.count == 1, case let .success(url) = results[0] {
                    saved = url.path
                }
                check(saved == path, "success reports the path (\(saved ?? "none"))")
                check(contents() == "first", "the document is in the file")
                check(!presented && sheet() == nil, "the panel is closed and the binding reset")
                exportAgain()
            }
        }
    }
}

FileExporterApp.main()
