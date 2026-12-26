// What does composeRecording(from:) report for places that hold no recording?
import Foundation
import TelephonyUtilities

func tree(_ url: URL) -> [String] {
    (FileManager.default.enumerator(atPath: url.path)?.allObjects as? [String] ?? []).sorted()
}
func attempt(_ url: URL, _ label: String) async {
    do { try await RecordingMediaComposer.composeRecording(from: url); print("\(label): returned") }
    catch {
        let e = error as NSError
        print("\(label): threw \(String(reflecting: type(of: error))) domain=\(e.domain) code=\(e.code)")
    }
}
let base = FileManager.default.temporaryDirectory.appendingPathComponent("tu-probe")
try? FileManager.default.removeItem(at: base)
let empty = base.appendingPathComponent("empty"), file = base.appendingPathComponent("file.m4a")
try FileManager.default.createDirectory(at: empty, withIntermediateDirectories: true)
try Data("not audio".utf8).write(to: file)
await attempt(base.appendingPathComponent("missing"), "missing path")
await attempt(empty, "empty directory")
print("  directory afterwards:", tree(empty))
await attempt(file, "text file named m4a")
await attempt(URL(string: "https://example.invalid/a")!, "https URL")
print("tree afterwards:", tree(base))
