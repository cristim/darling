// SPDX-License-Identifier: Apache-2.0
// SwiftData: uniqueness in DefaultStore as measured on macOS 26 (PROBES.md, P37). Uses the -enable-testing build.
// Marker: SWIFTOVL-SWIFTDATA-8C15
import Darwin
import Foundation
@testable import SwiftData

let marker = "SWIFTOVL-SWIFTDATA-8C15"
var failures = 0
setvbuf(stdout, nil, _IONBF, 0)
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

final class Item: PersistentModel {
    var persistentBackingData: any BackingData<Item>
    init(backingData: any BackingData<Item>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] {
        [
            .init(name: "key", keypath: \Item.key, defaultValue: nil, metadata: Schema.Attribute(.unique)),
            .init(name: "shelf", keypath: \Item.shelf, defaultValue: nil),
            .init(name: "slot", keypath: \Item.slot, defaultValue: nil),
            .init(name: "note", keypath: \Item.note, defaultValue: nil),
            .init(name: "to", keypath: \Item.to, defaultValue: nil, metadata: Schema.Relationship()),
            .init(name: "tags", keypath: \Item.tags, defaultValue: [Item](), metadata: Schema.Relationship()),
            .init(name: "place", keypath: \Item.note, metadata: Schema.Unique<Item>([\Item.shelf, \Item.slot])),
        ]
    }
    var key: String? { get { getValue(forKey: \.key) } set { setValue(forKey: \.key, to: newValue) } }
    var shelf: Int? { get { getValue(forKey: \.shelf) } set { setValue(forKey: \.shelf, to: newValue) } }
    var slot: Int? { get { getValue(forKey: \.slot) } set { setValue(forKey: \.slot, to: newValue) } }
    var note: Int? { get { getValue(forKey: \.note) } set { setValue(forKey: \.note, to: newValue) } }
    var to: Item? { get { getValue(forKey: \.to) } set { setValue(forKey: \.to, to: newValue) } }
    var tags: [Item] { get { getValue(forKey: \.tags) } set { setValue(forKey: \.tags, to: newValue) } }
}

func item(_ key: String?, note: Int? = nil, shelf: Int? = nil, slot: Int? = nil, to: Item? = nil, tags: [Item] = []) -> Item {
    let result = Item(backingData: Item.createBackingData())
    result.key = key
    result.note = note
    result.shelf = shelf
    result.slot = slot
    result.to = to
    result.tags = tags
    return result
}
let state = EditingState()
let store = try DefaultStore(ModelConfiguration(schema: Schema([Item.self]), isStoredInMemoryOnly: true))
func snapshot(_ model: Item) -> DefaultSnapshot {
    var related: [PersistentIdentifier: any BackingData] = [:]
    return DefaultSnapshot(from: model.persistentBackingData, relatedBackingDatas: &related)
}
func save(_ inserted: [Item] = [], updated: [DefaultSnapshot] = [], deleted: [DefaultSnapshot] = []) throws
    -> (ids: [PersistentIdentifier], result: DataStoreSaveChangesResult<DefaultSnapshot>) {
    let temporary = inserted.map { $0.persistentModelID }
    let result = try store.save(DataStoreSaveChangesRequest(inserted: inserted.map(snapshot), updated: updated, deleted: deleted, editingState: state))
    return (temporary.map { result.remappedIdentifiers[$0]! }, result)
}
func row(_ id: PersistentIdentifier) -> DefaultSnapshot? { try! store.cachedSnapshots(for: [id], editingState: state)[id] }
func edited(_ id: PersistentIdentifier, _ values: [String: StoredValue]) -> DefaultSnapshot {
    DefaultSnapshot(persistentIdentifier: id, values: row(id)!.values.merging(values) { $1 })
}
func key(_ value: String) -> StoredValue { .string(value) }

// 1: an insert that matches a stored row.
let first = item("target"), second = item("other target")
let tagA = item("a"), tagB = item("b"), tagC = item("c")
let seed = try save([first, second, tagA, tagB, tagC])
let (firstID, secondID, a, b, c) = (seed.ids[0], seed.ids[1], seed.ids[2], seed.ids[3], seed.ids[4])
func stored(_ id: PersistentIdentifier) -> Item { Item(backingData: ModelBackingData<Item>(baseline: [:], modelID: id, host: nil)) }
let owner = try save([item("k", note: 5, to: stored(firstID), tags: [stored(a), stored(b)])]).ids[0]
let upsert = try save([item("k", note: nil, tags: [stored(b), stored(c)])])
check(upsert.ids == [owner] && row(owner) != nil, "the stored row and its identifier stay")
check(row(owner)?.values["note"] == .null && row(owner)?.values["to"] == .ref(nil), "plain values and to-ones are overwritten, nil included")
check(row(owner)?.values["tags"] == .refs([a, b, c]), "to-many values merge, each once")
check(upsert.result.snapshotsToReregister[owner]?.values["tags"] == .refs([a, b, c]), "the merged row is to be reregistered")
_ = try save([item("k", note: 8, to: stored(secondID))])
check(row(owner)?.values["to"] == .ref(secondID) && row(owner)?.values["note"] == .int(8) && row(owner)?.values["tags"] == .refs([a, b, c]), "a second upsert overwrites a to-one and keeps the to-many")

// 2: two inserts with one value in one save.
let x = item("x"), y = item("y")
let early = item("dup", note: 1, tags: [x]), late = item("dup", note: 2, tags: [y, x])
let twice = try save([x, y, early, late])
check(twice.ids[2] == twice.ids[3] && row(twice.ids[2])?.values["note"] == .int(2), "one row, with the later insert's values")
check(row(twice.ids[2])?.values["tags"] == .refs([twice.ids[0], twice.ids[1]]), "their to-many values merge")
let same = try save([item("m"), item("m")])
check(same.ids[0] == same.ids[1], "no error for two equal inserts")
let m1 = item("n"), m2 = item("n")
let both = try save([m1, m2, item("list", tags: [m1, m2])])
check(row(both.ids[2])?.values["tags"] == .refs([both.ids[0]]), "a to-many naming two inserts that became one row holds it once")

// 3: an update that makes a duplicate removes the updated row.
let keeper = try save([item("kept", note: 1)]).ids[0]
let mover = try save([item("moving", note: 2)]).ids[0]
let watcher = try save([item("watcher", to: stored(mover), tags: [stored(mover), stored(keeper)])]).ids[0]
_ = try save(updated: [edited(mover, ["key": key("kept")])])
check(row(mover) == nil && row(keeper)?.values["note"] == .int(1), "the later row moving onto a value is gone, the holder unchanged")
check(row(watcher)?.values["to"] == .ref(nil) && row(watcher)?.values["tags"] == .refs([keeper]), "references to it are cleaned up")
let low = try save([item("low")]).ids[0], high = try save([item("high")]).ids[0]
_ = try save(updated: [edited(low, ["key": key("high")]), edited(high, ["note": .int(3)])])
check(row(low) == nil && row(high)?.values["note"] == .int(3), "the row that had the value stays, though its key is larger and it was updated too")
// Nine rows more make the two keys differ in length, so text order and number order disagree.
var batch = try save((0..<9).map { item("p\($0)") }).ids
while String(describing: batch.last!.integerKey!).count == String(describing: batch.first!.integerKey!).count {
    batch += try save((0..<9).map { item("q\($0 + batch.count)") }).ids
}
let small = batch.first!, large = batch.last!
check(String(large.integerKey!) < String(small.integerKey!), "these two keys sort differently as text")
_ = try save(updated: [edited(large, ["key": key("new")]), edited(small, ["key": key("new")])])
check(row(small)?.values["key"] == key("new") && row(large) == nil, "of two rows moving to one new value the smaller primary key stays")
let composite = try save([item("c1", shelf: 1, slot: 1), item("c2", shelf: 1, slot: 2)]).ids
_ = try save(updated: [edited(composite[1], ["slot": .int(1)])])
check(row(composite[0]) != nil && row(composite[1]) == nil, "a composite constraint behaves the same")

// 4: a swap.
let one = try save([item("one")]).ids[0], two = try save([item("two")]).ids[0]
_ = try save(updated: [edited(one, ["key": key("two")]), edited(two, ["key": key("one")])])
check(row(one)?.values["key"] == key("two") && row(two)?.values["key"] == key("one"), "two rows may swap values in one save")

// 5: deleted and inserted in one save.
let doomed = try save([item("reuse", note: 1, tags: [stored(a)])]).ids[0]
let reused = try save([item("reuse", note: 5)], deleted: [row(doomed)!])
check(reused.ids[0] != doomed && row(doomed) == nil && row(reused.ids[0])?.values["note"] == .int(5), "the insert is a normal new row")
check(row(reused.ids[0])?.values["tags"] == .refs([]) && reused.result.snapshotsToReregister.isEmpty, "nothing of the deleted row is merged")

// 6: nil never matches.
let nils = try save([item(nil), item(nil), item(nil, shelf: 4), item(nil, shelf: 4)]).ids
check(Set(nils).count == 4, "nil unique values make separate rows")

// Values freed and claimed within a request.
let holder = try save([item("k1", shelf: 20, slot: 1)]).ids[0]
let freed = try save([item("k2", shelf: 20, slot: 1), item("k1", shelf: 21, slot: 5)])
check(freed.ids[0] == holder && freed.ids[1] != holder, "an insert does not match a value its row no longer has")
_ = try save([item("moved on")], updated: [edited(holder, ["key": key("elsewhere")])])
let taker = try save([item("k2")]).ids[0]
check(taker != holder, "an update frees its old value")
do {
    _ = try save([item("elsewhere", shelf: 21, slot: 5)], updated: [edited(holder, ["note": .int(99)])])
    check(false, "an insert matching two rows throws")
} catch {
    check(error as? SwiftDataError == .modelValidationFailure, "an insert matching two rows throws")
}
check(row(holder)?.values["note"] == .null, "a failed save changes nothing")

if failures == 0 { print("PASS: \(marker)") } else { print("FAILED: \(failures) checks"); exit(1) }
