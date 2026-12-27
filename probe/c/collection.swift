import UIKit
import AppIntents
struct I: AppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
struct E: AppEntity { static let typeDisplayRepresentation: TypeDisplayRepresentation = "E"; var id: String; var displayRepresentation: DisplayRepresentation { "e" }; static let defaultQuery = Q() }
struct Q: EntityQuery { func entities(for ids: [String]) async throws -> [E] { ids.map { E(id: $0) } } }
@MainActor final class S: NSObject, UICollectionViewAppIntentsDataSource { func collectionView(_ c: UICollectionView, appEntityIdentifierForItemAt p: IndexPath) -> EntityIdentifier? { nil } }
@MainActor func f(_ v: UICollectionView, _ s: S) { v.appIntentsDataSource = s; let x: (any UICollectionViewAppIntentsDataSource)? = v.appIntentsDataSource; _ = x }
