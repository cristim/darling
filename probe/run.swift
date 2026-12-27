import UIKit
import AppIntents
struct J: UISceneAppIntent { static let title: LocalizedStringResource = "t"; var n = 1; func perform() async throws -> some IntentResult { .result() } }
struct K: TargetContentProvidingIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } }
struct Outer { struct Inner: UISceneAppIntent { static let title: LocalizedStringResource = "t"; func perform() async throws -> some IntentResult { .result() } } }
struct Own: UISceneAppIntent { static let title: LocalizedStringResource = "t"; var contentIdentifier: String { "own" }; func perform() async throws -> some IntentResult { .result() } }
@main struct Main { @MainActor static func main() async {
	setvbuf(stdout, nil, _IONBF, 0)
	print("content", J().contentIdentifier, "|", K().contentIdentifier, "|", Outer.Inner().contentIdentifier, "|", Own().contentIdentifier, "| persistent", J.persistentIdentifier, K.persistentIdentifier, Outer.Inner.persistentIdentifier)
	print("scene", J().uiScene == nil, "as any", (Own() as any TargetContentProvidingIntent).contentIdentifier)
	print("end"); exit(0)
} }
