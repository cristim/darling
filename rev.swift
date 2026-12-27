import Foundation
@testable import SwiftData
setvbuf(stdout, nil, _IONBF, 0)
final class Item: PersistentModel {
    var persistentBackingData: any BackingData<Item>
    init(backingData: any BackingData<Item>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] { [
        .init(name: "k", keypath: \Item.k, defaultValue: nil, metadata: Schema.Attribute(.unique)),
        .init(name: "p", keypath: \Item.p, defaultValue: nil, metadata: Schema.Attribute(.unique)),
        .init(name: "to", keypath: \Item.to, defaultValue: nil, metadata: Schema.Relationship(inverse: \Item.from)),
        .init(name: "from", keypath: \Item.from, defaultValue: [Item](), metadata: Schema.Relationship()),
    ] }
    var k: Int? { get { getValue(forKey: \.k) } set { setValue(forKey: \.k, to: newValue) } }
    var p: Int? { get { getValue(forKey: \.p) } set { setValue(forKey: \.p, to: newValue) } }
    var to: Item? { get { getValue(forKey: \.to) } set { setValue(forKey: \.to, to: newValue) } }
    var from: [Item] { get { getValue(forKey: \.from) } set { setValue(forKey: \.from, to: newValue) } }
}
func item(_ k: Int?, _ p: Int? = nil) -> Item { let r = Item(backingData: Item.createBackingData()); r.k = k; r.p = p; return r }
func fresh() throws -> DefaultStore { try DefaultStore(ModelConfiguration(schema: Schema([Item.self]), isStoredInMemoryOnly: true)) }
func snap(_ m: Item) -> DefaultSnapshot { var r: [PersistentIdentifier: any BackingData] = [:]; return DefaultSnapshot(from: m.persistentBackingData, relatedBackingDatas: &r) }
let state = EditingState()
func save(_ s: DefaultStore, _ i: [Item] = [], _ u: [DefaultSnapshot] = [], _ d: [DefaultSnapshot] = []) throws -> [PersistentIdentifier] {
    let t = i.map { $0.persistentModelID }
    let r = try s.save(DataStoreSaveChangesRequest(inserted: i.map(snap), updated: u, deleted: d, editingState: state))
    return t.map { r.remappedIdentifiers[$0]! }
}
func row(_ s: DefaultStore, _ id: PersistentIdentifier) -> DefaultSnapshot? { try! s.cachedSnapshots(for: [id], editingState: state)[id] }
func edit(_ r: DefaultSnapshot, _ v: [String: StoredValue]) -> DefaultSnapshot { DefaultSnapshot(persistentIdentifier: r.persistentIdentifier, values: r.values.merging(v) { $1 }) }
do { // A: stale update restores a reference to a deleted row
    let s = try fresh(), a = item(1), b = item(2); a.to = b
    let id = try save(s, [a, b]); let stale = row(s, id[0])!
    _ = try save(s, [], [], [row(s, id[1])!]); print("A after delete", row(s, id[0])!.values["to"] == .ref(nil))
    _ = try save(s, [], [edit(stale, ["p": .int(7)])]); print("A dangling reference stored", row(s, id[0])!.values["to"] == .ref(id[1]), "target exists", row(s, id[1]) != nil)
}
do { // B: two objects with one identifier, both updated to a taken value
    var both = 0, one = 0, lost = 0
    for _ in 0..<200 { let s = try fresh(); let z = try save(s, [item(9)])[0]; let id = try save(s, [item(1), item(1)]); let e = edit(row(s, id[0])!, ["k": .int(9)])
        _ = try save(s, [], [e, e]); switch (row(s, z) != nil, row(s, id[0]) != nil) { case (true, true): both += 1; case (true, false): one += 1; default: lost += 1 } }
    print("B duplicates kept", both, "updated row dropped", one, "other", lost)
}
for flip in [false, true] { // C
    let s = try fresh(); let z = try save(s, [item(9, 9)])[0], one = try save(s, [item(1, 1)])[0], two = try save(s, [item(2, 2)])[0]
    let (y, x, px) = flip ? (two, one, 1) : (one, two, 2)
    _ = try save(s, [], [edit(row(s, y)!, ["p": .int(Int64(px))]), edit(row(s, x)!, ["k": .int(9)])])
    print("C z", row(s, z) != nil, "y", row(s, y) != nil, "x", row(s, x) != nil)
}
do { // D: inverse of an overwritten to-one
    let s = try fresh(), o = item(5), d = item(1); d.to = o; o.from = [d]
    let id = try save(s, [o, d]); _ = try save(s, [item(1)])
    print("D to", row(s, id[1])!.values["to"] == .ref(nil), "inverse still lists it", row(s, id[0])!.values["from"] == .refs([id[1]]))
}
do { // E: an empty constraint
    let e = Schema([Item.self]); e.entities[0].uniquenessConstraints = [[]]
    let s = try DefaultStore(ModelConfiguration(schema: e, isStoredInMemoryOnly: true)); print("E rows from three inserts", Set(try save(s, [item(1), item(2), item(3)])).count)
}
