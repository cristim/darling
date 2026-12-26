import AppIntents
import Foundation
import UniformTypeIdentifiers

struct Document: FileEntity {
	static var persistentIdentifier: String { "Document" }
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Document"
	static var defaultQuery = DocumentQuery()
	static var supportedContentTypes: [UTType] { [.png] }
	var id: FileEntityIdentifier
	var displayRepresentation: DisplayRepresentation { "A document" }
}
struct DocumentQuery: EntityQuery {
	func entities(for identifiers: [FileEntityIdentifier]) async throws -> [Document] { identifiers.map { Document(id: $0) } }
}
print("compiled")
