// A type of our own that opens an item of our own. No perform() of its own.
import AppIntents
import Foundation

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: String
	var displayRepresentation: DisplayRepresentation { "Note" }
}

struct NoteQuery: EntityQuery {
	func entities(for identifiers: [String]) async throws -> [Note] { identifiers.map { Note(id: $0) } }
}

struct Open: OpenIntent {
	static var title: LocalizedStringResource = "Open"
	@Parameter(title: "Note") var target: Note
}

func open() -> Open {
	setbuf(stdout, nil)
	var intent = Open()
	intent.target = Note(id: "n1")
	return intent
}

func report(_ error: Error) {
	let e = error as NSError
	print("p: threw domain=\(e.domain) code=\(e.code)")
}
