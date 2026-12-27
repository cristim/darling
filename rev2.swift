import Foundation
@testable import SwiftData
setvbuf(stdout, nil, _IONBF, 0)
final class Dot: PersistentModel {
    var persistentBackingData: any BackingData<Dot>
    init(backingData: any BackingData<Dot>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] { [.init(name: "to", keypath: \Dot.to, defaultValue: nil, metadata: Schema.Relationship())] }
    var to: Club? { get { getValue(forKey: \.to) } set { setValue(forKey: \.to, to: newValue) } }
}
final class Club: PersistentModel {
    var persistentBackingData: any BackingData<Club>
    init(backingData: any BackingData<Club>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] { [
        .init(name: "k", keypath: \Club.k, defaultValue: 0, metadata: Schema.Attribute(.unique)),
        .init(name: "p", keypath: \Club.p, defaultValue: 0, metadata: Schema.Attribute(.unique)),
        .init(name: "dots", keypath: \Club.dots, defaultValue: [Dot](), metadata: Schema.Relationship(inverse: \Dot.to)),
        .init(name: "parent", keypath: \Club.parent, defaultValue: nil, metadata: Schema.Relationship()),
        .init(name: "children", keypath: \Club.children, defaultValue: [Club](), metadata: Schema.Relationship(inverse: \Club.parent)),
    ] }
    var k: Int { get { getValue(forKey: \.k) } set { setValue(forKey: \.k, to: newValue) } }
    var p: Int { get { getValue(forKey: \.p) } set { setValue(forKey: \.p, to: newValue) } }
    var dots: [Dot] { get { getValue(forKey: \.dots) } set { setValue(forKey: \.dots, to: newValue) } }
    var parent: Club? { get { getValue(forKey: \.parent) } set { setValue(forKey: \.parent, to: newValue) } }
    var children: [Club] { get { getValue(forKey: \.children) } set { setValue(forKey: \.children, to: newValue) } }
}
let state = EditingState()
func fresh() throws -> DefaultStore { try DefaultStore(ModelConfiguration(schema: Schema([Club.self, Dot.self]), isStoredInMemoryOnly: true)) }
func new(_ e: String, _ v: [String: StoredValue]) -> DefaultSnapshot { DefaultSnapshot(persistentIdentifier: .temporary(entityName: e), values: v) }
func club(_ n: Int, parent: PersistentIdentifier? = nil) -> DefaultSnapshot { new("Club", ["k": .int(Int64(n)), "p": .int(Int64(n)), "dots": .refs([]), "parent": .ref(parent), "children": .refs([])]) }
func send(_ s: DefaultStore, _ i: [DefaultSnapshot] = [], _ u: [DefaultSnapshot] = []) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
    try s.save(DataStoreSaveChangesRequest(inserted: i, updated: u, deleted: [], editingState: state)) }
func add(_ s: DefaultStore, _ i: [DefaultSnapshot]) throws -> [PersistentIdentifier] { let r = try send(s, i); return i.map { r.remappedIdentifiers[$0.persistentIdentifier]! } }
func row(_ s: DefaultStore, _ id: PersistentIdentifier) -> DefaultSnapshot? { try! s.cachedSnapshots(for: [id], editingState: state)[id] }
func edit(_ s: DefaultStore, _ id: PersistentIdentifier, _ v: [String: StoredValue]) -> DefaultSnapshot { DefaultSnapshot(persistentIdentifier: id, values: row(s, id)!.values.merging(v) { $1 }) }
do { let s = try fresh(), i = try add(s, [club(1), club(2), club(3), club(4)])
    do { _ = try send(s, [], [edit(s, i[0], ["p": .int(2)]), edit(s, i[2], ["k": .int(1), "p": .int(8)]), edit(s, i[3], ["p": .int(2)])]); print("R B saved, rows", i.map { row(s, $0) != nil }) } catch { print("R B threw", error) } }
do { let s = try fresh(), i = try add(s, [club(9), club(1), club(2)]), d = try add(s, [new("Dot", ["to": .ref(i[1])])])[0]
    _ = try send(s, [], [edit(s, i[1], ["dots": .refs([d])])])
    let r = try send(s, [], [edit(s, i[1], ["p": .int(2)]), edit(s, i[2], ["k": .int(9)])])
    print("R C dot points at the holder", row(s, d)!.values["to"] == .ref(i[0]), "holder lists it", row(s, i[0])!.values["dots"] == .refs([d]), "rows left", i.map { row(s, $0) != nil }, "remapped", r.remappedIdentifiers.count) }
do { let s = try fresh(), i = try add(s, [club(1), club(2)])
    _ = try send(s, [], [edit(s, i[1], ["parent": .ref(i[0])]), edit(s, i[0], ["children": .refs([i[1]])])]); _ = try send(s, [], [edit(s, i[1], ["k": .int(1)])])
    print("R E own parent", row(s, i[0])!.values["parent"] == .ref(i[0]), "own child", row(s, i[0])!.values["children"] == .refs([i[0]])) }
do { var first = 0; for _ in 0..<100 { let s = try fresh(), i = try add(s, [club(1), club(2), club(3)]); _ = try send(s, [club(1, parent: i[2]), club(2, parent: i[2])])
    if row(s, i[2])!.values["children"] == .refs([i[0], i[1]]) { first += 1 } }; print("R G children in key order", first, "of 100") }
