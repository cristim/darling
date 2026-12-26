import AppIntents
import Foundation

enum Rotation: String, AppEnum {
	case left, right
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Rotation"
	static var caseDisplayRepresentations: [Rotation: DisplayRepresentation] = [.left: "Left", .right: "Right"]
}

struct Rotate: AppIntent {
	static var title: LocalizedStringResource = "Rotate"
	@Parameter(title: "Rotation", default: .right) var rotation: Rotation
	@Parameter(title: "Note") var note: String?
	@Parameter(title: "Name", default: "none") var name: String
	@Parameter(title: "Copy", default: true) var copy: Bool

	static var parameterSummary: some ParameterSummary {
		ParameterSummaryWhenCondition<Rotate, IntentParameterSummary<Rotate>, IntentParameterSummary<Rotate>>(\.$rotation, .equalTo, .left) { Summary("Rotate to the \(\.$rotation)") } otherwise: { Summary("Rotate") }
	}

	func perform() async throws -> some IntentResult { .result() }
}
print("compiled")
