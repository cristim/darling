// The intent and its types as they are in tests/src/appintents_parameters.swift, which macOS refused.
import AppIntents
import Foundation

enum Rotation: String, AppEnum {
	case left, right
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Rotation"
	static var caseDisplayRepresentations: [Rotation: DisplayRepresentation] = [.left: "Left", .right: "Right"]
}

struct Page: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Page"
	static var defaultQuery = PageQuery()
	var id: Int
	@Property(title: "Name") var name: String
	@Property(title: "Rotation") var rotation: Rotation?
	@Property() var number: Int
	var displayRepresentation: DisplayRepresentation { "A page" }
	init(id: Int, name: String) {
		self.id = id
		self.name = name
	}
}

struct PageQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [Page] { identifiers.map { Page(id: $0, name: "\($0)") } }
}

struct Rotate: AppIntent {
	static var title: LocalizedStringResource = "Rotate"

	@Parameter(title: "Pages") var pages: [Page]
	@Parameter(title: "Rotation", default: .right) var rotation: Rotation
	@Parameter(title: "Note", description: "Is written on each page.") var note: String?
	@Parameter(title: "Name", default: "none", inputOptions: String.IntentInputOptions(multiline: true)) var name: String
	@Parameter(title: "Copy", default: true, displayName: Bool.IntentDisplayName(true: "Yes", false: "No")) var copy: Bool
	@Parameter(description: "A factor.", default: 1.5, controlStyle: .slider, inclusiveRange: (0.5, 2)) var scale: Double
	@Parameter(title: "File", requestValueDialog: "Which file?") var file: IntentFile?

	static var parameterSummary: some ParameterSummary {
		When(\.$rotation, .equalTo, .left) {
			Summary("Rotate \(\.$pages) to the \(\.$rotation)")
		} otherwise: {
			Summary("Rotate \(\.$pages)", table: "Intents") {
				\.$note
				\.$copy
			}
		}
	}

	func perform() async throws -> some IntentResult {
		if pages.isEmpty { throw $pages.needsValueError("Which pages?") }
		return .result()
	}
}

print("compiled")
