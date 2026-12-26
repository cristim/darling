// The summary is as it is on the page "Adding parameters to an app intent" of Apple's documentation.
import AppIntents
import Foundation

struct TrailEntity: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Trail"
	static var defaultQuery = TrailQuery()
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A trail" }
}
struct TrailQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [TrailEntity] { identifiers.map { TrailEntity(id: $0) } }
}

struct TrailInfo: AppIntent {
	static var title: LocalizedStringResource = "Trail"
    @Parameter(title: "Trail", description: "The trail to get information on.")
    var trail: TrailEntity
    static var parameterSummary: some ParameterSummary {
        Summary("Get information on \(\.$trail)")
    }
	func perform() async throws -> some IntentResult { .result() }
}
print("compiled")
