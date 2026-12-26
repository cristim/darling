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
let open = OpenNote()
open.target = Note(id: 2)
print("before: target", open.target.id)
let result: IntentResultContainer<Int, OpenNote, Never, IntentDialog> = .result(value: 6, opensIntent: open, dialog: "Opening.")
print("result: opensIntent", present(result.opensIntent), "value", present(result.value), "dialog", present(result.dialog))
print("after: target", open.target.id)
if let kept = result.opensIntent { print("kept: target", kept.target.id) }
if let value = result.value { print("value", value) }
