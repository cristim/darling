import Foundation
import CoreTransferable
import UniformTypeIdentifiers
let base = URL(fileURLWithPath: "/tmp/d", isDirectory: true)
let types = ["public.utf8-plain-text","public.plain-text","public.utf16-plain-text","public.text","public.data","public.json","public.jpeg","public.image","public.utf8-tab-separated-values-text","public.source-code","public.folder","com.apple.flat-rtfd"]
let names = ["plain","dot.name","x.txt","x.text","x.md","x.json","x.jpg","x.TXT","x.","","..","a/b"]
for i in types { guard let t = UTType(i) else { print("NOTYPE", i); continue }
  print("COMP", i, names.map { "\($0.debugDescription)->\(base.appendingPathComponent($0, conformingTo: t).path)" }.joined(separator: " | "))
  print("EXT", i, base.appendingPathComponent("plain").appendingPathExtension(for: t).lastPathComponent, base.appendingPathComponent("x.md").appendingPathExtension(for: t).lastPathComponent,
        "| NSString", ("plain" as NSString).appendingPathExtension(for: t), ("x.md" as NSString).appendingPathExtension(for: t))
}
struct One: Transferable {
  nonisolated(unsafe) static var type = UTType.data
  let name: String?
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(exportedContentType: type) { _ in Data("x".utf8) }.suggestedFileName { $0.name }
  }
}
for i in types { guard let t = UTType(i) else { continue }
  One.type = t
  var out: [String] = []
  for n in ["plain","dot.name","x.txt","x.md","x.jpg"] { do { out.append("\(n)->" + (try await One(name: n).withExportedFile(contentType: nil) { $0.lastPathComponent })) } catch { out.append("\(n) threw \(error)") } }
  do { out.append("nil->" + (try await One(name: nil).withExportedFile(contentType: nil) { $0.pathExtension })) } catch { out.append("nil threw \(error)") }
  print("NAME", i, out.joined(separator: " | "))
}
