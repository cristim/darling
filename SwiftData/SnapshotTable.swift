// SPDX-License-Identifier: Apache-2.0
// Written for Darling from the declarations in the macOS 26 SDK's SwiftData.swiftinterface and Apple's public
// documentation. No Apple binary or private source was read.

import Foundation

/// The committed rows of a DefaultStore, by entity.
@available(swift 5.9)
@available(macOS 15, iOS 18, tvOS 18, watchOS 11, visionOS 2, *)
struct SnapshotTable {
	private var rows: [String: [PersistentIdentifier: DefaultSnapshot]] = [:]
	/// The last primary key given out per entity. It outlives `removeAll`, so no identifier is used twice.
	private var lastKeys: [String: Int64] = [:]
	private let entityNames: Set<String>

	init(_ schema: Schema) throws {
		for entity in schema.entities {
			// A fetch of a parent would have to find its subclasses' rows (design R8).
			guard entity.superentityName == nil, entity.subentities.isEmpty else { throw DataStoreError.unsupportedFeature }
			// Not enforced yet, and accepting one would keep duplicates.
			guard entity.uniquenessConstraints.isEmpty, !entity.properties.contains(where: { $0.isUnique }) else {
				throw DataStoreError.unsupportedFeature
			}
		}
		entityNames = Set(schema.entities.map { $0.name })
	}

	subscript(identifier: PersistentIdentifier) -> DefaultSnapshot? {
		get { return rows[identifier.entityName]?[identifier] }
		set { rows[identifier.entityName, default: [:]][identifier] = newValue }
	}

	mutating func removeAll() {
		rows = [:]
	}

	/// Applies deletes, then updates, then inserts.
	mutating func save(_ request: DataStoreSaveChangesRequest<DefaultSnapshot>, storeIdentifier: String) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
		let deleted = Set(request.deleted.map { $0.persistentIdentifier })
		// A row that is already gone needs nothing more.
		for identifier in deleted { self[identifier] = nil }
		for snapshot in request.updated {
			// probe: P57 (an update of a row another context deleted)
			guard self[snapshot.persistentIdentifier] != nil else { throw SwiftDataError.modelValidationFailure }
			self[snapshot.persistentIdentifier] = snapshot
		}

		var remapped: [PersistentIdentifier: PersistentIdentifier] = [:]
		for snapshot in request.inserted {
			let entity = snapshot.persistentIdentifier.entityName
			guard entityNames.contains(entity) else { throw SwiftDataError.unknownSchema }
			let primaryKey = lastKeys[entity, default: 0] + 1
			lastKeys[entity] = primaryKey
			let identifier = try PersistentIdentifier.identifier(for: storeIdentifier, entityName: entity, primaryKey: primaryKey)
			remapped[snapshot.persistentIdentifier] = identifier
			self[identifier] = snapshot.copy(persistentIdentifier: identifier)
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

		return DataStoreSaveChangesResult(for: storeIdentifier, remappedIdentifiers: remapped)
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
