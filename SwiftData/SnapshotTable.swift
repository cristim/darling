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
			// probe: P37 (a nil value matches no other row, as in SQL)
			let values = names.compactMap { snapshot.values[$0] }.filter { $0 != .null }
			return values.count == names.count ? UniqueKey(entity: entity, names: names, values: values) : nil
		}
	}

	/// Applies deletes, then updates, then inserts. An insert that matches a row under a uniqueness constraint replaces it.
	mutating func save(_ request: DataStoreSaveChangesRequest<DefaultSnapshot>, storeIdentifier: String) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
		let deleted = Set(request.deleted.map { $0.persistentIdentifier })
		// A row that is already gone needs nothing more.
		for identifier in deleted { self[identifier] = nil }
		for snapshot in request.updated {
			// probe: P57 (an update of a row another context deleted)
			guard self[snapshot.persistentIdentifier] != nil else { throw SwiftDataError.modelValidationFailure }
			self[snapshot.persistentIdentifier] = snapshot
		}

		var index: [UniqueKey: PersistentIdentifier] = [:]
		for row in rows.values.flatMap({ $0.values }) {
			for key in try uniqueKeys(of: row) {
				// probe: P37 (the error of an update that makes a duplicate)
				guard index.updateValue(row.persistentIdentifier, forKey: key) == nil else { throw SwiftDataError.modelValidationFailure }
			}
		}

		var remapped: [PersistentIdentifier: PersistentIdentifier] = [:]
		var replaced: Set<PersistentIdentifier> = []
		for snapshot in request.inserted {
			let entity = snapshot.persistentIdentifier.entityName
			let keys = try uniqueKeys(of: snapshot)
			let matches = Set(keys.compactMap { index[$0] })
			// One insert cannot become two rows.
			guard matches.count <= 1 else { throw SwiftDataError.modelValidationFailure }
			let identifier: PersistentIdentifier
			if let match = matches.first, let old = self[match] {
				identifier = match
				replaced.insert(match)
				for key in try uniqueKeys(of: old) { index[key] = nil }
			} else {
				let primaryKey = lastKeys[entity, default: 0] + 1
				lastKeys[entity] = primaryKey
				identifier = try PersistentIdentifier.identifier(for: storeIdentifier, entityName: entity, primaryKey: primaryKey)
			}
			remapped[snapshot.persistentIdentifier] = identifier
			self[identifier] = snapshot.copy(persistentIdentifier: identifier)
			for key in keys { index[key] = identifier }
		}

		// References are rewritten once every new identifier is known.
		for identifier in request.updated.map({ $0.persistentIdentifier }) + remapped.values {
			guard let row = self[identifier]?.copy(persistentIdentifier: identifier, remappedIdentifiers: remapped) else { continue }
			// A temporary identifier left here is a model the request should have inserted.
			guard row.values.values.allSatisfy({ $0.references.allSatisfy { $0.storeIdentifier != nil } }) else {
				throw SwiftDataError.modelValidationFailure
			}
			self[identifier] = row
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

extension StoredValue {
	/// The identifiers a relationship value holds.
	fileprivate var references: [PersistentIdentifier] {
		switch self {
		case .ref(let identifier): return identifier.map { [$0] } ?? []
		case .refs(let identifiers): return identifiers
		default: return []
		}
	}
}
