import UIKit
import AppIntents
struct I: AppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
struct E: AppEntity { static let typeDisplayRepresentation: TypeDisplayRepresentation = "E"; var id: String; var displayRepresentation: DisplayRepresentation { "e" }; static let defaultQuery = Q() }
struct Q: EntityQuery { func entities(for ids: [String]) async throws -> [E] { ids.map { E(id: $0) } } }
func f() { let x: DisplayRepresentation.Image? = DisplayRepresentation.Image(systemName: "star", tintColor: UIColor.red, symbolConfiguration: UIImage.SymbolConfiguration(pointSize: 3)); _ = x }
