import AppIntents
import Foundation
setvbuf(stdout, nil, _IOLBF, 0)

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: String
	var displayRepresentation: DisplayRepresentation { "A note" }
}
struct NoteQuery: EntityQuery {
	func entities(for identifiers: [String]) async throws -> [Note] { identifiers.map { Note(id: $0) } }
}

func describe(_ name: String, _ given: String, _ kept: String) {
	print(name, "given", given.count, given.utf16.count, given.utf8.count, "kept", kept.count, kept.utf16.count, kept.utf8.count)
	print(name, "first \(kept.prefix(12)) last \(kept.suffix(12))")
	print(name, "whole", given == kept, "start", given.hasPrefix(kept), "end", given.hasSuffix(kept), "contained", given.contains(kept))
	print(name, "in common at the start", zip(given, kept).prefix { $0 == $1 }.count,
	      "at the end", zip(given.reversed(), kept.reversed()).prefix { $0 == $1 }.count)
}
func probe(_ name: String, _ given: String) {
	describe(name, given, EntityIdentifier(for: Note.self, identifier: given).identifier)
}
// Numbers of five digits from 10000 on, so that a piece shows where it comes from.
func letters(_ count: Int) -> String { String((0..<(count / 5 + 1)).map { String(10000 + $0) }.joined().prefix(count)) }
print("limit", EntityIdentifier.valueMaximumLength)
for count in [4095, 4096, 4097, 5000, 9000] { probe("ascii\(count)", letters(count)) }
let long = Note(id: letters(5000))
describe("entity5000", long.id, EntityIdentifier(for: long).identifier)
