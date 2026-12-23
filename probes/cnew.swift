import Foundation
import UniformTypeIdentifiers
struct Mirror: Equatable {
	let t: UniformTypeIdentifiers.UTType
	var identifier: String { t.identifier }
	init(t: UniformTypeIdentifiers.UTType) { self.t = t }
	init?(_ s: String) { guard let x = UniformTypeIdentifiers.UTType(s) else { return nil }; t = x }
}
extension Mirror: Codable {
	private enum CodingKeys: CodingKey {
		case identifier
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.singleValueContainer()
		try container.encode(identifier)
	}

	public init(from decoder: any Decoder) throws {
		let identifier: String
		if let fields = try? decoder.container(keyedBy: CodingKeys.self) {
			identifier = try fields.decode(String.self, forKey: .identifier)
		} else {
			identifier = try decoder.singleValueContainer().decode(String.self)
		}
		guard let type = Mirror(identifier) else {
			throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
				debugDescription: "\(identifier) is not a valid type identifier"))
		}
		self = type
	}
}
let apple = try! JSONEncoder().encode([UTType.png, .folder, UTType(filenameExtension: "vdunknownext")!])
let applePlist = try! PropertyListEncoder().encode([UTType.png, .folder])
func d<T: Decodable>(_ t: T.Type, _ s: String) -> String { do { return "\(try JSONDecoder().decode([T].self, from: Data(s.utf8)).count) ok" } catch DecodingError.typeMismatch(_, let c) { return "typeMismatch \(c.codingPath.count)" } catch DecodingError.keyNotFound(let k, let c) { return "keyNotFound \(k.stringValue) \(c.codingPath.count)" } catch DecodingError.valueNotFound(_, let c) { return "valueNotFound \(c.codingPath.count)" } catch DecodingError.dataCorrupted(let c) { return "dataCorrupted \(c.codingPath.count)" } catch { return "other error" } }
print("apple json:", (try? JSONDecoder().decode([Mirror].self, from: apple))?.map(\.identifier) ?? ["FAILS"])
print("apple plist:", (try? PropertyListDecoder().decode([Mirror].self, from: applePlist))?.map(\.identifier) ?? ["FAILS"])
let ours = try! JSONEncoder().encode([Mirror(t: .png), Mirror(t: .folder)])
print("ours read by apple:", String(decoding: ours, as: UTF8.self), (try? JSONDecoder().decode([UTType].self, from: ours))?.map(\.identifier) ?? ["FAILS"])
for s in [#"[{"identifier":"public.png"}]"#, #"["public.png"]"#, #"[{"identifier":"not a type"}]"#, #"["not a type"]"#, #"[{"identifier":5}]"#, #"[{"identifier":null}]"#, "[{}]", "[5]", "[null]", #"[["public.png"]]"#] { print(s, "| ours:", d(Mirror.self, s), "| apple:", d(UTType.self, s)) }
