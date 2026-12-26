// The summary is as it is on the page "Adding parameters to an app intent" of Apple's documentation.
import AppIntents
import Foundation

struct CollectionEntity: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Collection"
	static var defaultQuery = CollectionQuery()
	var id: Int
	var displayRepresentation: DisplayRepresentation { "A collection" }
}
struct CollectionQuery: EntityQuery {
	func entities(for identifiers: [Int]) async throws -> [CollectionEntity] { identifiers.map { CollectionEntity(id: $0) } }
}

enum Activity: String, AppEnum {
	case biking, hiking
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Activity"
	static var caseDisplayRepresentations: [Activity: DisplayRepresentation] = [.biking: "Biking", .hiking: "Hiking"]
}
struct Suggest: AppIntent {
	static var title: LocalizedStringResource = "Suggest"
	@Parameter(title: "Activity") var activity: Activity
	@Parameter(title: "Location") var location: String?
	@Parameter(title: "Radius") var searchRadius: Int
	@Parameter(title: "Collection") var trailCollection: CollectionEntity?
    static var parameterSummary: some ParameterSummary {
        Switch(\.$activity) {
            Case(.biking) {
                When(\.$location, .hasAnyValue) {
                    Summary("Ride a bike within \(\.$searchRadius) of \(\.$location)")
                } otherwise: {
                    When(\.$trailCollection, .hasAnyValue) {
                        Summary("Pick a bike ride from \(\.$trailCollection)")
                    } otherwise: {
                        Summary("Suggest bike rides from \(\.$trailCollection) or near \(\.$location)")
                    }
                }
            }
            DefaultCase() {
                When(\.$location, .hasAnyValue) {
                    Summary("Suggest \(\.$activity) trails within \(\.$searchRadius) of \(\.$location)")
                } otherwise: {
                    When(\.$trailCollection, .hasAnyValue) {
                        Summary("Suggest \(\.$activity) trails from \(\.$trailCollection)")
                    } otherwise: {
                        Summary("Suggest \(\.$activity) trails from \(\.$trailCollection) or near \(\.$location)")
                    }
                }
            }
        }
    }
	func perform() async throws -> some IntentResult { .result() }
}
print("compiled")
