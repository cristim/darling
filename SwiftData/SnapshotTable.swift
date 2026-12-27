// SPDX-License-Identifier: Apache-2.0
// Written for Darling from the declarations in the macOS 26 SDK's SwiftData.swiftinterface and Apple's public
// documentation. No Apple binary or private source was read.

import Foundation

/// The committed rows of a DefaultStore, by entity.
@available(swift 5.9)
@available(macOS 15, iOS 18, tvOS 18, watchOS 11, visionOS 2, *)
struct SnapshotTable {
	/// The values one row claims under one uniqueness constraint.
	private struct UniqueKey: Hashable {
		let entity: String
		let names: [String]
		let values: [StoredValue]
	}

	private var rows: [String: [PersistentIdentifier: DefaultSnapshot]] = [:]
	/// The last primary key given out per entity. It outlives `removeAll`, so no identifier is used twice.
	private var lastKeys: [String: Int64] = [:]
	/// The uniqueness constraints of every entity of the schema.
	private let constraints: [String: Set<[String]>]

	init(_ schema: Schema) throws {
		var constraints: [String: Set<[String]>] = [:]
		for entity in schema.entities {
			// A fetch of a parent would have to find its subclasses' rows (design R8).
			guard entity.superentityName == nil, entity.subentities.isEmpty else { throw DataStoreError.unsupportedFeature }
			let unique = entity.uniquenessConstraints + entity.properties.filter { $0.isUnique }.map { [$0.name] }
			// Matching a relationship would need identifiers that this save has not assigned yet.
			guard unique.joined().allSatisfy({ entity.attributesByName[$0] != nil }) else { throw DataStoreError.unsupportedFeature }
			constraints[entity.name] = Set(unique)
		}
		self.constraints = constraints
	}

	subscript(identifier: PersistentIdentifier) -> DefaultSnapshot? {
		get { return rows[identifier.entityName]?[identifier] }
		set { rows[identifier.entityName, default: [:]][identifier] = newValue }
	}

	mutating func removeAll() {
		rows = [:]
	}

	private func uniqueKeys(of snapshot: DefaultSnapshot) throws -> [UniqueKey] {
		let entity = snapshot.persistentIdentifier.entityName
		guard let unique = constraints[entity] else { throw SwiftDataError.unknownSchema }
		return unique.compactMap { names in
			// A nil value matches no other row (P37).
			let values = names.compactMap { snapshot.values[$0] }.filter { $0 != .null }
			return values.count == names.count ? UniqueKey(entity: entity, names: names, values: values) : nil
		}
	}

	/// The values claimed once the updates are in. An update that takes a claimed value removes its row (P37).
	private mutating func indexRows(previous: [PersistentIdentifier: DefaultSnapshot]) throws
		-> (index: [UniqueKey: PersistentIdentifier], dropped: Set<PersistentIdentifier>) {
		var index: [UniqueKey: PersistentIdentifier] = [:]
		var dropped: Set<PersistentIdentifier> = []
		// A value a row had before the request stays its own.
		for row in rows.values.flatMap({ $0.values }) {
			var held = try uniqueKeys(of: row)
			if let old = previous[row.persistentIdentifier] { held = held.filter(Set(try uniqueKeys(of: old)).contains) }
			for key in held { index[key] = row.persistentIdentifier }
		}
		// guess: of two rows updated to one new value the smaller primary key stays
		for identifier in previous.keys.sorted(by: { $0.integerKey! < $1.integerKey! }) {
			let keys = try uniqueKeys(of: self[identifier]!)
			if keys.allSatisfy({ index[$0] == nil || index[$0] == identifier }) {
				for key in keys { index[key] = identifier }
			} else {
				self[identifier] = nil
				index = index.filter { $0.value != identifier }
				dropped.insert(identifier)
			}
		}
		return (index, dropped)
	}

	/// Applies deletes, then updates, then inserts. An insert that matches a row under a uniqueness constraint merges into it.
	mutating func save(_ request: DataStoreSaveChangesRequest<DefaultSnapshot>, storeIdentifier: String) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
		var deleted = Set(request.deleted.map { $0.persistentIdentifier })
		// A row that is already gone needs nothing more.
		for identifier in deleted { self[identifier] = nil }
		var previous: [PersistentIdentifier: DefaultSnapshot] = [:]
		for snapshot in request.updated {
			// probe: P57 (an update of a row another context deleted)
			guard let old = self[snapshot.persistentIdentifier] else { throw SwiftDataError.modelValidationFailure }
			previous[snapshot.persistentIdentifier] = old
			self[snapshot.persistentIdentifier] = snapshot
		}

		var (index, dropped) = try indexRows(previous: previous)
		deleted.formUnion(dropped)

		var remapped: [PersistentIdentifier: PersistentIdentifier] = [:]
		var replaced: Set<PersistentIdentifier> = []
		for snapshot in request.inserted {
			let entity = snapshot.persistentIdentifier.entityName
			let keys = try uniqueKeys(of: snapshot)
			let matches = Set(keys.compactMap { index[$0] })
			// One insert cannot become two rows.
			guard matches.count <= 1 else { throw SwiftDataError.modelValidationFailure }
			let identifier: PersistentIdentifier
			// Unlike macOS (P37), the inserted model takes the stored row's identifier, so its later changes are saved.
			if let match = matches.first, let old = self[match] {
				identifier = match
				replaced.insert(match)
				for key in try uniqueKeys(of: old) { index[key] = nil }
				self[identifier] = old.upserting(snapshot)
			} else {
				let primaryKey = lastKeys[entity, default: 0] + 1
				lastKeys[entity] = primaryKey
				identifier = try PersistentIdentifier.identifier(for: storeIdentifier, entityName: entity, primaryKey: primaryKey)
				self[identifier] = snapshot.copy(persistentIdentifier: identifier)
			}
			remapped[snapshot.persistentIdentifier] = identifier
			for key in keys { index[key] = identifier }
		}

		// References are rewritten once every new identifier is known.
		for identifier in request.updated.map({ $0.persistentIdentifier }) + remapped.values {
			guard let row = self[identifier]?.copy(persistentIdentifier: identifier, remappedIdentifiers: remapped) else { continue }
			// A temporary identifier left here is a model the request should have inserted.
			guard row.values.values.allSatisfy({ $0.references.allSatisfy { $0.storeIdentifier != nil } }) else {
				throw SwiftDataError.modelValidationFailure
			}
			// A to-many holds a model once, also when two inserts became one row.
			self[identifier] = DefaultSnapshot(persistentIdentifier: identifier, values: row.values.mapValues { $0.withoutRepeats })
		}

		if !deleted.isEmpty {
			rows = rows.mapValues { $0.mapValues { row in
				DefaultSnapshot(persistentIdentifier: row.persistentIdentifier,
					values: row.values.mapValues { $0.mappingReferences { deleted.contains($0) ? nil : $0 } })
			} }
		}

		var reregister: [PersistentIdentifier: DefaultSnapshot] = [:]
		for identifier in replaced { reregister[identifier] = self[identifier] }
		return DataStoreSaveChangesResult(for: storeIdentifier, remappedIdentifiers: remapped, snapshotsToReregister: reregister)
	}
}

extension DefaultSnapshot {
	/// This row after an insert matched it: the insert's values win, nil included, and a to-many keeps its members too (P37).
	fileprivate func upserting(_ insert: DefaultSnapshot) -> DefaultSnapshot {
		return DefaultSnapshot(persistentIdentifier: persistentIdentifier, values: values.merging(insert.values) { old, new in
			switch (old, new) {
			case (.refs(let kept), .refs(let added)): return .refs(kept + added)
			// guess: a to-many the insert leaves nil adds nothing
			case (.refs, .ref(nil)): return old
			default: return new
			}
		})
	}
}

extension StoredValue {
	fileprivate var withoutRepeats: StoredValue {
		guard case .refs(let identifiers) = self else { return self }
		var seen: Set<PersistentIdentifier> = []
		return .refs(identifiers.filter { seen.insert($0).inserted })
	}

	/// The identifiers a relationship value holds.
	fileprivate var references: [PersistentIdentifier] {
		switch self {
		case .ref(let identifier): return identifier.map { [$0] } ?? []
		case .refs(let identifiers): return identifiers
		default: return []
		}
	}
}
