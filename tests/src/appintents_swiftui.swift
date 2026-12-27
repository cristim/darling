// Copyright (C) 2026 Darling Developers
//
// The view modifiers that AppIntents adds to SwiftUI: they do not change the size of a view, and AppEntityVisualState
// is a set of its six states. Not compared with macOS: the SDK of macOS 26.7 does not have the modifiers.
import AppIntents
import Foundation
import SwiftUI
import _AppIntents_SwiftUI

struct Note: AppEntity {
	static var typeDisplayRepresentation: TypeDisplayRepresentation = "Note"
	static var defaultQuery = NoteQuery()
	var id: String
	var displayRepresentation: DisplayRepresentation { "A note" }
}

struct NoteQuery: EntityQuery {
	func entities(for identifiers: [String]) async throws -> [Note] { identifiers.map { Note(id: $0) } }
}

@main
struct Main {
	@MainActor static var failures = 0
	@MainActor static func check(_ ok: Bool, _ what: String) {
		print(ok ? "ok: \(what)" : "FAIL: \(what)")
		if !ok { failures += 1 }
	}

	@MainActor static func size(_ view: some View) -> CGSize {
		var size = CGSize.zero
		ImageRenderer(content: view).render { rendered, _ in size = rendered }
		return size
	}

	@MainActor static func main() {
		let identifier = EntityIdentifier(for: Note.self, identifier: "1")
		let view = Color.red.frame(width: 30, height: 20)
		let plain = size(view)
		check(plain == CGSize(width: 30, height: 20), "the plain view")
		check(size(view.appEntityIdentifier(identifier)) == plain, "an identifier")
		check(size(view.appEntityIdentifier(nil)) == plain, "no identifier")
		check(size(view.appEntityIdentifier(forSelectionType: String.self) { EntityIdentifier(for: Note.self, identifier: $0) })
			== plain, "identifiers for a selection")
		check(size(view.appEntity(Note(id: "1"), state: [])) == plain, "an entity")
		check(size(view.appEntity(entityType: Note.self, identifier: "1", state: AppEntityVisualState(isSelected: true)))
			== plain, "a type and an identifier")

		let states = [AppEntityVisualState(isSelected: true), AppEntityVisualState(isHighlighted: true),
			AppEntityVisualState(isFocused: true), AppEntityVisualState(isDisabled: true),
			AppEntityVisualState(isEditing: true), AppEntityVisualState(isPrimary: true)]
		let all = AppEntityVisualState(isSelected: true, isHighlighted: true, isFocused: true, isDisabled: true,
			isEditing: true, isPrimary: true)
		check(AppEntityVisualState().isEmpty && AppEntityVisualState() == [], "the empty state")
		check(states.allSatisfy { !$0.isEmpty && all.contains($0) }, "all states contain each state")
		check(states.reduce(into: []) { $0.formUnion($1) } == all, "the union of the six states")
		check(states.indices.allSatisfy { a in states.indices.allSatisfy { a == $0 || states[a].isDisjoint(with: states[$0]) } },
			"the states are different")
		check(all.subtracting(states[0]) == AppEntityVisualState(isHighlighted: true, isFocused: true, isDisabled: true,
			isEditing: true, isPrimary: true), "all but the selected state")
		print(failures == 0 ? "PASS" : "FAILED: \(failures)")
		exit(failures == 0 ? 0 : 1)
	}
}
