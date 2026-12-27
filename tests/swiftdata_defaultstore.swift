// SPDX-License-Identifier: Apache-2.0
// SwiftData: DefaultStore in memory, driven through the internal request initializers, so this uses the -enable-testing build.
// Marker: SWIFTOVL-SWIFTDATA-6E02
import Darwin
import Foundation
@testable import SwiftData

let marker = "SWIFTOVL-SWIFTDATA-6E02"
var failures = 0
setvbuf(stdout, nil, _IONBF, 0)
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

final class Person: PersistentModel {
    var persistentBackingData: any BackingData<Person>
    init(backingData: any BackingData<Person>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] {
        [
            .init(name: "name", keypath: \Person.name, defaultValue: ""),
            .init(name: "email", keypath: \Person.email, defaultValue: nil, metadata: Schema.Attribute(.unique)),
            .init(name: "shelf", keypath: \Person.shelf, defaultValue: 0),
            .init(name: "slot", keypath: \Person.slot, defaultValue: nil),
            .init(name: "friend", keypath: \Person.friend, defaultValue: nil, metadata: Schema.Relationship()),
            .init(name: "others", keypath: \Person.others, defaultValue: [Person](), metadata: Schema.Relationship()),
            .init(name: "place", keypath: \Person.name, metadata: Schema.Unique<Person>([\Person.shelf, \Person.slot])),
        ]
    }
    var name: String { get { getValue(forKey: \.name) } set { setValue(forKey: \.name, to: newValue) } }
    var email: String? { get { getValue(forKey: \.email) } set { setValue(forKey: \.email, to: newValue) } }
    var shelf: Int { get { getValue(forKey: \.shelf) } set { setValue(forKey: \.shelf, to: newValue) } }
    var slot: Int? { get { getValue(forKey: \.slot) } set { setValue(forKey: \.slot, to: newValue) } }
    var friend: Person? { get { getValue(forKey: \.friend) } set { setValue(forKey: \.friend, to: newValue) } }
    var others: [Person] { get { getValue(forKey: \.others) } set { setValue(forKey: \.others, to: newValue) } }
}

func person(_ name: String, email: String? = nil, shelf: Int = 0, slot: Int? = nil) -> Person {
    let result = Person(backingData: Person.createBackingData())
    result.name = name
    result.email = email
    result.shelf = shelf
    result.slot = slot
    return result
}
func snapshot(_ model: Person) -> DefaultSnapshot {
    var related: [PersistentIdentifier: any BackingData] = [:]
    return DefaultSnapshot(from: model.persistentBackingData, relatedBackingDatas: &related)
}
/// The snapshot of a saved row with some values replaced.
func edited(_ row: DefaultSnapshot, _ values: [String: StoredValue]) -> DefaultSnapshot {
    DefaultSnapshot(persistentIdentifier: row.persistentIdentifier, values: row.values.merging(values) { $1 })
}

let schema = Schema([Person.self])
let memory = ModelConfiguration("mem", schema: schema, isStoredInMemoryOnly: true)
let state = EditingState()
func save(_ store: DefaultStore, inserted: [DefaultSnapshot] = [], updated: [DefaultSnapshot] = [], deleted: [DefaultSnapshot] = []) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
    try store.save(DataStoreSaveChangesRequest(inserted: inserted, updated: updated, deleted: deleted, editingState: state))
}
func row(_ store: DefaultStore, _ id: PersistentIdentifier) -> DefaultSnapshot? {
    try! store.cachedSnapshots(for: [id], editingState: state)[id]
}
func fails(_ label: String, with expected: any Error & Equatable, _ body: () throws -> Void) {
    func matches<E: Error & Equatable>(_ error: any Error, _ expected: E) -> Bool { error as? E == expected }
    do { try body(); check(false, "\(label): nothing thrown") } catch { check(matches(error, expected), "\(label): \(type(of: error))") }
}

// Opening.
let store = try DefaultStore(memory)
check(store.name == "mem" && store.configuration == memory && store.schema === schema, "a store keeps its configuration, name and schema")
let other = try DefaultStore(memory, migrationPlan: nil)
check(UUID(uuidString: store.identifier) != nil && other.identifier != store.identifier, "each in-memory store has its own identifier")
fails("a store file is not written yet", with: DataStoreError.unsupportedFeature) { _ = try DefaultStore(ModelConfiguration(schema: schema, url: URL(fileURLWithPath: "/tmp/never.store"))) }
fails("no schema", with: SwiftDataError.loadIssueModelContainer) { _ = try DefaultStore(ModelConfiguration(isStoredInMemoryOnly: true)) }
func open(_ entities: Schema) throws -> DefaultStore { try DefaultStore(ModelConfiguration(schema: entities, isStoredInMemoryOnly: true)) }
let base = Schema.Entity("Base", subentities: Schema.Entity("Derived"))
fails("an entity with subentities", with: DataStoreError.unsupportedFeature) { _ = try open(Schema(base)) }
let orphan = Schema.Entity("Derived")
orphan.superentityName = "Base"
fails("an entity with a superentity", with: DataStoreError.unsupportedFeature) { _ = try open(Schema(orphan)) }
let constrained = Schema.Entity("Row")
constrained.uniquenessConstraints = [["missing"]]
fails("a constraint over something that is not an attribute", with: DataStoreError.unsupportedFeature) { _ = try open(Schema(constrained)) }

// Insert: permanent identifiers, references rewritten.
let ada = person("Ada", email: "ada", shelf: 1), bob = person("Bob", shelf: 2)
ada.friend = bob
bob.others = [ada, bob]
let adaTemporary = ada.persistentModelID, bobTemporary = bob.persistentModelID
let first = try save(store, inserted: [snapshot(ada), snapshot(bob)])
let adaID = first.remappedIdentifiers[adaTemporary]!, bobID = first.remappedIdentifiers[bobTemporary]!
check(first.storeIdentifier == store.identifier && first.remappedIdentifiers.count == 2 && first.snapshotsToReregister.isEmpty, "an insert remaps every temporary identifier")
check(adaID.storeIdentifier == store.identifier && adaID.entityName == "Person" && adaID != bobID, "permanent identifiers name the store and entity and differ")
check(row(store, adaID)?.persistentIdentifier == adaID && row(store, adaTemporary) == nil, "rows are kept under permanent identifiers only")
check(row(store, adaID)?.values["friend"] == .ref(bobID) && row(store, bobID)?.values["others"] == .refs([adaID, bobID]), "references to new rows are rewritten, forward ones too")
check(row(store, bobID)?.values["email"] == .null, "two rows may both have no unique value")

// Update.
_ = try save(store, updated: [edited(row(store, adaID)!, ["name": .string("Ada L")])])
check(row(store, adaID)?.values["name"] == .string("Ada L") && row(store, bobID)?.values["name"] == .string("Bob"), "an update replaces its row only")
fails("an update of a row that does not exist", with: SwiftDataError.modelValidationFailure) { _ = try save(store, updated: [snapshot(person("ghost"))]) }
let stray = person("stray", shelf: 3)
stray.friend = person("never inserted", shelf: 4)
fails("a reference to a model not in the request", with: SwiftDataError.modelValidationFailure) { _ = try save(store, inserted: [snapshot(stray)]) }
fails("an entity the schema lacks", with: SwiftDataError.unknownSchema) {
    let id = try PersistentIdentifier.identifier(for: "x", entityName: "Nothing", primaryKey: 1)
    _ = try save(store, inserted: [DefaultSnapshot(persistentIdentifier: id, values: [:])])
}

// Uniqueness: an insert that matches replaces the row.
let again = person("Ada again", email: "ada", shelf: 5)
let againTemporary = again.persistentModelID
let follower = person("follower", shelf: 6)
follower.friend = again
let followerTemporary = follower.persistentModelID
let upsert = try save(store, inserted: [snapshot(follower), snapshot(again)])
check(upsert.remappedIdentifiers[againTemporary] == adaID && row(store, adaID)?.values["name"] == .string("Ada again"), "a matching insert takes over the existing row")
check(Array(upsert.snapshotsToReregister.keys) == [adaID] && upsert.snapshotsToReregister[adaID]?.values["name"] == .string("Ada again"), "the replaced row is to be reregistered")
check(row(store, upsert.remappedIdentifiers[followerTemporary]!)?.values["friend"] == .ref(adaID), "a reference to the replacing insert follows it")
let one = person("one", shelf: 7, slot: 1), two = person("two", shelf: 7, slot: 1), three = person("three", shelf: 7, slot: 2)
let oneID = one.persistentModelID, twoID = two.persistentModelID, threeID = three.persistentModelID
let pair = try save(store, inserted: [snapshot(one), snapshot(two), snapshot(three)])
check(pair.remappedIdentifiers[oneID] == pair.remappedIdentifiers[twoID] && pair.remappedIdentifiers[threeID] != pair.remappedIdentifiers[oneID], "a composite constraint matches only when every value does")
check(row(store, pair.remappedIdentifiers[oneID]!)?.values["name"] == .string("two"), "of two duplicates in one request the later wins")
let sharedID = pair.remappedIdentifiers[oneID]!
fails("an insert matching two rows", with: SwiftDataError.modelValidationFailure) { _ = try save(store, inserted: [snapshot(person("both", email: "ada", shelf: 7, slot: 1))]) }
fails("an update that makes a duplicate", with: SwiftDataError.modelValidationFailure) {
    _ = try save(store, updated: [edited(row(store, bobID)!, ["email": .string("ada")])])
}
check(row(store, bobID)?.values["email"] == .null && row(store, adaID)?.values["name"] == .string("Ada again"), "a failed save changes nothing")
// The replaced values are free again.
_ = try save(store, updated: [edited(row(store, bobID)!, ["email": .string("bob")])])
_ = try save(store, inserted: [snapshot(person("new ada", email: "ada", shelf: 8))], updated: [edited(row(store, adaID)!, ["email": .string("old")])])
check(row(store, adaID)?.values["email"] == .string("old"), "an update frees its old value for an insert of the same request")
_ = try save(store, updated: [edited(row(store, adaID)!, ["email": .string("bob")]), edited(row(store, bobID)!, ["email": .string("old")])])
check(row(store, adaID)?.values["email"] == .string("bob"), "two rows may swap unique values in one save")

// A value the replaced row gave up is free within the same request.
let holder = person("holder", email: "k1", shelf: 20, slot: 1)
let holderTemporary = holder.persistentModelID
let holderID = try save(store, inserted: [snapshot(holder)]).remappedIdentifiers[holderTemporary]!
let replacement = person("replacement", email: "k2", shelf: 20, slot: 1), claimant = person("claimant", email: "k1", shelf: 21)
let claimantTemporary = claimant.persistentModelID
let freed = try save(store, inserted: [snapshot(replacement), snapshot(claimant)])
check(freed.remappedIdentifiers[claimantTemporary] != holderID && row(store, holderID)?.values["name"] == .string("replacement"), "an insert does not match a value its row no longer has")

// Delete: references go with the row.
let gone = row(store, adaID)!
let reused = person("takes the email", email: "bob", shelf: 9)
let reusedTemporary = reused.persistentModelID
let removal = try save(store, inserted: [snapshot(reused)], deleted: [gone])
check(row(store, adaID) == nil && removal.remappedIdentifiers[reusedTemporary] != adaID, "a deleted row is gone and does not match an insert")
check(row(store, bobID)?.values["others"] == .refs([bobID]), "a to-many drops a deleted row")
_ = try save(store, deleted: [row(store, bobID)!])
check(row(store, sharedID) != nil && row(store, upsert.remappedIdentifiers[followerTemporary]!)?.values["friend"] == .ref(nil), "a to-one to a deleted row is emptied")
check((try? save(store, deleted: [gone])) != nil, "deleting a row that is already gone does nothing")

// erase, and a store that may not save.
try store.erase()
check(row(store, sharedID) == nil, "erase removes every row")
let fresh = person("after", shelf: 7, slot: 1)
let freshTemporary = fresh.persistentModelID
let after = try save(store, inserted: [snapshot(fresh)])
check(after.snapshotsToReregister.isEmpty && ![adaID, bobID, sharedID].contains(after.remappedIdentifiers[freshTemporary]!), "after erase nothing matches and no identifier is used again")
store.initializeState(for: state); store.invalidateState(for: state)
check(row(store, after.remappedIdentifiers[freshTemporary]!) != nil, "the editing state methods leave the rows alone")
let readOnly = try DefaultStore(ModelConfiguration("ro", schema: schema, isStoredInMemoryOnly: true, allowsSave: false))
fails("save without allowsSave", with: DataStoreError.unsupportedFeature) { _ = try save(readOnly, inserted: [snapshot(person("x"))]) }
fails("erase without allowsSave", with: DataStoreError.unsupportedFeature) { try readOnly.erase() }

if failures == 0 { print("PASS: \(marker)") } else { print("FAILED: \(failures) checks"); exit(1) }
