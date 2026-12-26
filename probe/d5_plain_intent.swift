import AppIntents
import Foundation
setvbuf(stdout, nil, _IOLBF, 0)

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A note" }
}
struct NoteQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Note] { identifiers.map { Note(id: $0) } }
}

struct OpenNote: OpenIntent {
	static var title: LocalizedStringResource = "Open Note"
	@Parameter(title: "Note") var target: Note
	func perform() async throws -> some IntentResult { .result() }
}
struct Plain: AppIntent {
	static var title: LocalizedStringResource = "Plain"
	@Parameter(title: "Number") var number: Int
	func perform() async throws -> some IntentResult { .result() }
}
func present<T>(_ value: T?) -> String { value == nil ? "nil" : "present" }
let plain = Plain()
plain.number = 7
let result: IntentResultContainer<Never, Plain, Never, Never> = .result(opensIntent: plain)
print("result: opensIntent", present(result.opensIntent))
if let kept = result.opensIntent { print("kept: number", kept.number) }
