import Foundation
import UniformTypeIdentifiers
func show(_ w: String, _ v: Any) { print("\(w): \(v)") }
func keys(_ t: UTType) -> String { t.tags.map { "\($0.key.rawValue)=\($0.value)" }.sorted().joined(separator: " ") }
for t: UTType in [.folder, .directory, .png, .item, .volume, .applicationBundle, .package] { show("tags \(t.identifier)", "[\(keys(t))]") }
show("dynamic tags", keys(UTType(filenameExtension: "vdunknownext")!))
let e = JSONEncoder(); e.outputFormatting = [.sortedKeys]
struct W: Codable { var t: UTType }
struct O: Codable { var t: UTType? }
func j<T: Encodable>(_ v: T) -> String { (try? String(data: e.encode(v), encoding: .utf8)!) ?? "error" }
show("json top", j(UTType.png)); show("json array", j([UTType.png, .folder])); show("json field", j(W(t: .png)))
show("json dynamic", j(UTType(filenameExtension: "vdunknownext")!))
let p = PropertyListEncoder(); p.outputFormat = .xml
show("plist", String(data: try! p.encode(W(t: .png)), encoding: .utf8)!)
func d(_ s: String) { do { let u = try JSONDecoder().decode(UTType.self, from: Data(s.utf8)); show("decode \(s)", u.identifier + " declared=\(u.isDeclared)") } catch let x as DecodingError { switch x { case .typeMismatch(let t, let c): show("decode \(s)", "typeMismatch \(t) path=\(c.codingPath.map{$0.stringValue}) \(c.debugDescription)"); case .keyNotFound(let k, let c): show("decode \(s)", "keyNotFound \(k.stringValue) \(c.debugDescription)"); case .dataCorrupted(let c): show("decode \(s)", "dataCorrupted path=\(c.codingPath.map{$0.stringValue}) \(c.debugDescription)"); case .valueNotFound(let t, _): show("decode \(s)", "valueNotFound \(t)"); @unknown default: show("decode \(s)", "other") } } catch { show("decode \(s)", "error") } }
for s in ["\"public.png\"", "{\"identifier\":\"public.png\"}", "{\"identifier\":\"PUBLIC.PNG\"}", "{\"identifier\":\"org.example.unknown\"}", "{\"identifier\":\"not a type\"}", "{\"identifier\":\"\"}", "{\"identifier\":5}", "{\"identifier\":null}", "{}", "5", "null", "[\"public.png\"]"] { d(s) }
