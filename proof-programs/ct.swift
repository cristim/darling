import Foundation
import CoreTransferable
import UniformTypeIdentifiers
struct Own: Error { let n = 7 }
let root = FileManager.default.temporaryDirectory.appendingPathComponent("ctprobe-\(ProcessInfo.processInfo.processIdentifier)")
func show(_ e: Error) -> String { let n = e as NSError; return "\(type(of: e)) domain=\(n.domain) code=\(n.code) desc=\(e)" }

struct Cond: Transferable {
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(exportedContentType: .json) { _ in Data("J".utf8) }.exportingCondition { _ in false }.suggestedFileName("one")
    DataRepresentation(exportedContentType: .utf8PlainText) { _ in Data("T".utf8) }.exportingCondition { _ in true }.suggestedFileName("two")
  }
}
struct Named: Transferable {
  let name: String
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(exportedContentType: .utf8PlainText) { _ in Data("x".utf8) }.suggestedFileName { $0.name }
  }
}
struct BadCancel: Transferable {
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(contentType: .utf8PlainText, exporting: { _ in throw CancellationError() }, importing: { _ in throw CancellationError() })
  }
}
struct BadOwn: Transferable {
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(contentType: .utf8PlainText, exporting: { _ in throw Own() }, importing: { _ in throw Own() })
  }
}
struct Good: Transferable {
  let s: String
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(contentType: .utf8PlainText, exporting: { Data($0.s.utf8) }, importing: { Good(s: String(decoding: $0, as: UTF8.self)) })
  }
}
struct Ty: Transferable {
  let t: Int
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(exportedContentType: UTType("public.utf16-plain-text")!) { _ in Data("x".utf8) }.suggestedFileName("n16").exportingCondition { $0.t == 1 }
    DataRepresentation(exportedContentType: .data) { _ in Data("x".utf8) }.suggestedFileName("ndata").exportingCondition { $0.t == 2 }
    DataRepresentation(exportedContentType: .text) { _ in Data("x".utf8) }.suggestedFileName("ntext").exportingCondition { $0.t == 3 }
  }
}
nonisolated(unsafe) var received: URL?
struct Rec: Transferable {
  let url: URL
  static var transferRepresentation: some TransferRepresentation {
    FileRepresentation(contentType: .utf8PlainText, exporting: { SentTransferredFile($0.url) }, importing: { received = $0.file; return Rec(url: $0.file) })
  }
}
func attempt(_ label: String, _ body: () async throws -> String) async {
  do { print("CASE", label, "=>", try await body()) } catch { print("CASE", label, "=> threw", show(error)) }
}
@main struct Main {
  static func main() async throws {
    setvbuf(stdout, nil, _IONBF, 0)
    let fm = FileManager.default
    try fm.createDirectory(at: root, withIntermediateDirectories: true)
    if #available(macOS 26, *) {
      let p = NSItemProvider(); p.register(Cond())
      print("CASE 1 registered", p.registeredTypeIdentifiers)
      let d: String = await withCheckedContinuation { c in
        _ = p.loadDataRepresentation(forTypeIdentifier: "public.json") { data, e in c.resume(returning: data.map { "\($0.count) bytes" } ?? (e.map(show) ?? "nil")) } }
      print("CASE 1 load json", d)
    }
    if #available(macOS 26, *) {
      print("CASE 2 suggestedFilename", Cond().suggestedFilename ?? "nil")
      await attempt("2 withExportedFile") { try await Cond().withExportedFile(contentType: nil) { $0.lastPathComponent } }
      let f = root.appendingPathComponent("c2"); try fm.createDirectory(at: f, withIntermediateDirectories: true)
      await attempt("2 export") { try await Cond().export(to: f, contentType: nil).lastPathComponent }
      for (i, n) in ["../x.txt", "a/b.txt", "/abs.txt", "..", ".", "", "///", "../\u{301}v.txt", "plain", "dot.name"].enumerated() {
        let dir = root.appendingPathComponent("c3-\(i)/in"); try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        await attempt("3 \(n.debugDescription)") { let u = try await Named(name: n).export(to: dir, contentType: nil); return u.standardizedFileURL.path.replacingOccurrences(of: root.standardizedFileURL.path, with: "ROOT") }
        print("  files", (try? fm.subpathsOfDirectory(atPath: root.appendingPathComponent("c3-\(i)").path)) ?? [])
      }
      for t in 1...3 { await attempt("7 name by type \(t)") { try await Ty(t: t).withExportedFile(contentType: nil) { $0.lastPathComponent } } }
      await attempt("4 import cancel") { _ = try await BadCancel(importing: Data(), contentType: .utf8PlainText); return "ok" }
      await attempt("4 import own") { _ = try await BadOwn(importing: Data(), contentType: .utf8PlainText); return "ok" }
      await attempt("4 export cancel") { _ = try await BadCancel().exported(as: .utf8PlainText); return "ok" }
      await attempt("4 export own") { _ = try await BadOwn().exported(as: .utf8PlainText); return "ok" }
      await attempt("5 import supertype") { try await Good(importing: Data("g".utf8), contentType: .plainText).s }
      await attempt("5 import nil") { try await Good(importing: Data("g".utf8), contentType: nil).s }
      await attempt("5 import subtype") { try await Good(importing: Data("g".utf8), contentType: UTType(importedAs: "public.utf8-tab-separated-values-text")).s }
    }
    let src = root.appendingPathComponent("rec.txt"); try Data("r".utf8).write(to: src)
    let p = NSItemProvider(); p.register(Rec(url: src))
    let inside: Bool = await withCheckedContinuation { c in
      _ = p.loadTransferable(type: Rec.self) { r in c.resume(returning: received.map { fm.fileExists(atPath: $0.path) } ?? false) } }
    print("CASE 6 same file", received == src, "exists in completion", inside)
    print("CASE 6 after completion", received.map { fm.fileExists(atPath: $0.path) } ?? false)
    try await Task.sleep(nanoseconds: 2_000_000_000)
    print("CASE 6 after 2 s", received.map { fm.fileExists(atPath: $0.path) } ?? false)
  }
}
