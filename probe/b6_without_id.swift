import AppIntents
import Foundation
import UniformTypeIdentifiers

struct Document: FileEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Document"
	static var defaultQuery = DocumentQuery()
	static var supportedContentTypes: [UTType] { [.png] }
	var displayRepresentation: DisplayRepresentation { "A document" }
}
struct DocumentQuery: EntityQuery {
	func entities(for identifiers: [FileEntityIdentifier]) async throws -> [Document] { [] }
}
print("compiled")
