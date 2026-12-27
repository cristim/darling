// SPDX-License-Identifier: Apache-2.0
// SwiftData: DefaultStore's batch delete, driven through the internal request initializers, so this uses the -enable-testing
// build. Marker: SWIFTOVL-SWIFTDATA-B7D1
import Darwin
import Foundation
@testable import SwiftData

let marker = "SWIFTOVL-SWIFTDATA-B7D1"
var failures = 0
setvbuf(stdout, nil, _IONBF, 0)
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

/// A node with one relationship of each delete rule that matters.
final class Node: PersistentModel {
    var persistentBackingData: any BackingData<Node>
    init(backingData: any BackingData<Node>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] {
        [
            .init(name: "name", keypath: \Node.name, defaultValue: ""),
            .init(name: "friend", keypath: \Node.friend, defaultValue: nil, metadata: Schema.Relationship()),
            .init(name: "parts", keypath: \Node.parts, defaultValue: [Node](), metadata: Schema.Relationship(deleteRule: .cascade)),
            .init(name: "guards", keypath: \Node.guards, defaultValue: [Node](), metadata: Schema.Relationship(deleteRule: .deny)),
        ]
    }
    var name: String { get { getValue(forKey: \.name) } set { setValue(forKey: \.name, to: newValue) } }
    var friend: Node? { get { getValue(forKey: \.friend) } set { setValue(forKey: \.friend, to: newValue) } }
    var parts: [Node] { get { getValue(forKey: \.parts) } set { setValue(forKey: \.parts, to: newValue) } }
    var guards: [Node] { get { getValue(forKey: \.guards) } set { setValue(forKey: \.guards, to: newValue) } }
}

final class Stranger: PersistentModel {
    var persistentBackingData: any BackingData<Stranger>
    init(backingData: any BackingData<Stranger>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] { [] }
}

typealias E = PredicateExpressions
let schema = Schema([Node.self])
let state = EditingState()
var store = try DefaultStore(ModelConfiguration("mem", schema: schema, isStoredInMemoryOnly: true))

func stored(_ id: PersistentIdentifier) -> Node { Node(backingData: ModelBackingData<Node>(baseline: [:], modelID: id, host: nil)) }
@discardableResult
func insert(_ name: String, friend: PersistentIdentifier? = nil, parts: [PersistentIdentifier] = [],
    guards: [PersistentIdentifier] = []) throws -> PersistentIdentifier {
    let node = Node(backingData: Node.createBackingData())
    node.name = name
    node.friend = friend.map(stored)
    node.parts = parts.map(stored)
    node.guards = guards.map(stored)
    let temporary = node.persistentModelID
    var related: [PersistentIdentifier: any BackingData] = [:]
    let snapshot = DefaultSnapshot(from: node.persistentBackingData, relatedBackingDatas: &related)
    return try store.save(DataStoreSaveChangesRequest(inserted: [snapshot], updated: [], deleted: [], editingState: state))
        .remappedIdentifiers[temporary]!
}
func rows() -> [DefaultSnapshot] {
    try! store.fetch(DataStoreFetchRequest(editingState: state, descriptor: FetchDescriptor<Node>())).fetchedSnapshots
}
func names() -> String {
    rows().map { row in if case .string(let name)? = row.values["name"] { return name } else { return "?" } }.joined(separator: ",")
}
func row(_ id: PersistentIdentifier) -> DefaultSnapshot? { try! store.cachedSnapshots(for: [id], editingState: state)[id] }
func named(_ name: String) -> Predicate<Node> {
    Predicate<Node> { E.build_Equal(lhs: E.build_KeyPath(root: $0, keyPath: \.name), rhs: E.build_Arg(name)) }
}
func delete(_ predicate: Predicate<Node>?, includeSubclasses: Bool = true) throws {
    try store.delete(DataStoreBatchDeleteRequest(editingState: state, predicate: predicate, includeSubclasses: includeSubclasses))
}
func expect(_ wanted: String, _ label: String) {
    let got = names()
    check(got == wanted, got == wanted ? label : "\(label): got \(got), wanted \(wanted)")
}
func fails(_ label: String, with expected: any Error & Equatable, _ body: () throws -> Void) {
    func matches<E: Error & Equatable>(_ error: any Error, _ expected: E) -> Bool { error as? E == expected }
    do { try body(); check(false, "\(label): nothing thrown") } catch { check(matches(error, expected), "\(label): \(type(of: error))") }
}

// By predicate, and references to the gone rows.
let a = try insert("a")
let b = try insert("b", friend: a)
try delete(named("nobody"))
expect("a,b", "a predicate that selects nothing deletes nothing")
try delete(named("a"), includeSubclasses: false)
expect("b", "a predicate deletes what it selects")
check(row(b)?.values["friend"] == .ref(nil), "a to-one to a deleted row is emptied")
try insert("c")
try delete(nil)
expect("", "without a predicate every row goes")

// Cascade, followed to its end, also around a cycle.
let leaf = try insert("leaf")
let middle = try insert("middle", parts: [leaf])
let top = try insert("top", parts: [middle])
try insert("other", friend: leaf)
try store.save(DataStoreSaveChangesRequest(inserted: [], updated: [DefaultSnapshot(persistentIdentifier: leaf,
    values: row(leaf)!.values.merging(["parts": .refs([top])]) { $1 })], deleted: [], editingState: state))
try delete(named("top"))
expect("other", "cascade takes what it leads to")

// Deny.
try delete(nil)
let keeper = try insert("keeper")
try insert("held", guards: [keeper])
try insert("free")
fails("deny with a row that would stay", with: SwiftDataError.modelValidationFailure) { try delete(named("held")) }
fails("deny reached through cascade", with: SwiftDataError.modelValidationFailure) {
    try insert("owner", parts: [rows()[1].persistentIdentifier])
    try delete(named("owner"))
}
expect("keeper,held,free,owner", "a denied delete changes nothing")
try delete(nil)
expect("", "deny does not stop a delete that takes both ends")

// Errors.
_ = Schema([Stranger.self])
fails("a type the schema lacks", with: SwiftDataError.unknownSchema) {
    try store.delete(DataStoreBatchDeleteRequest<Stranger>(editingState: state, predicate: nil, includeSubclasses: true))
}
try insert("x")
let unwrapping = Predicate<Node> {
    E.build_Equal(lhs: E.build_ForcedUnwrap(E.build_flatMap(E.build_KeyPath(root: $0, keyPath: \.friend)) { E.build_KeyPath(root: $0, keyPath: \.name) }), rhs: E.build_Arg("x"))
}
do { try delete(unwrapping); check(false, "a predicate that throws fails the delete") } catch { check(true, "a predicate that throws fails the delete") }
expect("x", "and deletes nothing")

// Predicates run the model's own code: it may read the store, and save to it.
var hook: () -> Void = {}
extension Node {
    var hooked: String { hook(); return name }
}
let hooked = Predicate<Node> { E.build_contains(E.build_KeyPath(root: $0, keyPath: \.hooked), E.build_Arg("x")) }
signal(SIGALRM) { _ in
    puts("FAIL: a delete deadlocked or never ended")
    _exit(1)
}
alarm(10)
var seen = 0
hook = { seen = rows().count }
try delete(hooked)
check(seen == 1, "a predicate may fetch from the store")
expect("", "and its delete still happens")
try insert("x")
var saved = false
hook = {
    if saved { return }
    saved = true
    try! insert("x2")
    try! insert("y")
}
try delete(hooked)
expect("y", "a save made during the predicate is kept, and its rows are selected too")
alarm(0)

// A store that may not save.
store = try DefaultStore(ModelConfiguration("ro", schema: schema, isStoredInMemoryOnly: true, allowsSave: false))
fails("delete without allowsSave", with: DataStoreError.unsupportedFeature) { try delete(nil) }

if failures == 0 { print("PASS: \(marker)") } else { print("FAILED: \(failures) checks"); exit(1) }
