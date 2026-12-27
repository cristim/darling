import UIKit
import AppIntents
struct I: AppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
struct E: AppEntity { static let typeDisplayRepresentation: TypeDisplayRepresentation = "E"; var id: String; var displayRepresentation: DisplayRepresentation { "e" }; static let defaultQuery = Q() }
struct Q: EntityQuery { func entities(for ids: [String]) async throws -> [E] { ids.map { E(id: $0) } } }
@MainActor final class C: IntentSceneConfigurator { func application(_ a: UIApplication, sceneFor i: any AppIntent) async throws -> IntentSceneConfiguration { .newScene }
 func scene(_ s: UIScene, navigateToViewsFor i: any AppIntent) async throws {} }
