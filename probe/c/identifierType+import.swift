import UIKit
import AppIntents
import _AppIntents_UIKit
struct I: AppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
struct E: AppEntity { static let typeDisplayRepresentation: TypeDisplayRepresentation = "E"; var id: String; var displayRepresentation: DisplayRepresentation { "e" }; static let defaultQuery = Q() }
struct Q: EntityQuery { func entities(for ids: [String]) async throws -> [E] { ids.map { E(id: $0) } } }
@available(iOS 18.4, macCatalyst 18.4, *) func f() { let x = EntityIdentifier(for: E.self, identifier: "1"); _ = x }
