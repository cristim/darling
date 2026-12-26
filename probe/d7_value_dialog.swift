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
let result: IntentResultContainer<Int, Never, Never, IntentDialog> = .result(value: 6, dialog: "Done.")
print("result: value", present(result.value), result.value ?? -1, "dialog", present(result.dialog))
