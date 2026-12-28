// SPDX-License-Identifier: Apache-2.0
// SwiftData: ModelContext's identity map, insert, delete, lookup, pending changes, rollback, reset and editing state. Rows
// are written through the internal request initializers, so this uses the -enable-testing build. Marker: SWIFTOVL-SWIFTDATA-C13A
import Darwin
import Foundation
@_spi(SwiftDataPrivate) @testable import SwiftData

let marker = "SWIFTOVL-SWIFTDATA-C13A"
var failures = 0
setvbuf(stdout, nil, _IONBF, 0)
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// A wait that never ends must fail the run rather than hang it.
signal(SIGALRM) { _ in
    puts("FAIL: the test never ended")
    _exit(1)
}
alarm(50)

final class Owner: PersistentModel {
    var persistentBackingData: any BackingData<Owner>
    init(backingData: any BackingData<Owner>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] {
        [.init(name: "name", keypath: \Owner.name, defaultValue: ""),
         .init(name: "nick", keypath: \Owner.nick, defaultValue: nil),
         .init(name: "pets", keypath: \Owner.pets, defaultValue: [Pet](), metadata: Schema.Relationship())]
    }
    var nameSets = 0, nickSets = 0, petsSets = 0
    var name: String { get { getValue(forKey: \.name) } set { nameSets += 1; setValue(forKey: \.name, to: newValue) } }
    var nick: String? { get { getValue(forKey: \.nick) } set { nickSets += 1; setValue(forKey: \.nick, to: newValue) } }
    var pets: [Pet] { get { getValue(forKey: \.pets) } set { petsSets += 1; setValue(forKey: \.pets, to: newValue) } }
    convenience init(_ name: String) {
        self.init(backingData: Owner.createBackingData())
        self.name = name
    }
}
final class Pet: PersistentModel {
    var persistentBackingData: any BackingData<Pet>
    init(backingData: any BackingData<Pet>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] {
        [.init(name: "name", keypath: \Pet.name, defaultValue: ""),
         .init(name: "owner", keypath: \Pet.owner, defaultValue: nil, metadata: Schema.Relationship())]
    }
    var ownerSets = 0
    var name: String { get { getValue(forKey: \.name) } set { setValue(forKey: \.name, to: newValue) } }
    var owner: Owner? { get { getValue(forKey: \.owner) } set { ownerSets += 1; setValue(forKey: \.owner, to: newValue) } }
    convenience init(_ name: String) {
        self.init(backingData: Pet.createBackingData())
        self.name = name
    }
}
final class Stranger: PersistentModel {
    var persistentBackingData: any BackingData<Stranger>
    init(backingData: any BackingData<Stranger>) { persistentBackingData = backingData }
    static var schemaMetadata: [Schema.PropertyMetadata] { [.init(name: "name", keypath: \Stranger.name, defaultValue: "")] }
    var name: String { get { getValue(forKey: \.name) } set { setValue(forKey: \.name, to: newValue) } }
}

/// What the custom store was asked, with the editing state of each call.
var calls: [(String, UUID, String?)] = []
struct CustomConfiguration: DataStoreConfiguration {
    typealias Store = CustomStore
    var name: String
    var schema: Schema?
}
final class CustomStore: DataStore {
    typealias Configuration = CustomConfiguration
    typealias Snapshot = DefaultSnapshot
    let configuration: CustomConfiguration
    let identifier = "custom-store"
    var schema: Schema { configuration.schema! }
    var rows: [PersistentIdentifier: DefaultSnapshot] = [:]
    required init(_ configuration: CustomConfiguration, migrationPlan: (any SchemaMigrationPlan.Type)?) throws { self.configuration = configuration }
    func fetch<T: PersistentModel>(_ request: DataStoreFetchRequest<T>) throws -> DataStoreFetchResult<T, DefaultSnapshot> {
        DataStoreFetchResult(descriptor: request.descriptor, fetchedSnapshots: [])
    }
    func save(_ request: DataStoreSaveChangesRequest<DefaultSnapshot>) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
        DataStoreSaveChangesResult(for: identifier)
    }
    func initializeState(for state: EditingState) { calls.append(("initialize", state.id, state.author)) }
    func invalidateState(for state: EditingState) { calls.append(("invalidate", state.id, state.author)) }
    func cachedSnapshots(for identifiers: [PersistentIdentifier], editingState: EditingState) throws -> [PersistentIdentifier: DefaultSnapshot] {
        calls.append(("cached", editingState.id, editingState.author))
        var found: [PersistentIdentifier: DefaultSnapshot] = [:]
        for identifier in identifiers { found[identifier] = rows[identifier] }
        return found
    }
}

func memory() throws -> ModelContainer {
    try ModelContainer(for: Owner.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
}
/// A container whose store holds one owner and its pet.
func seeded(nick: String? = "A") throws -> (container: ModelContainer, owner: PersistentIdentifier, pet: PersistentIdentifier) {
    let container = try memory()
    let store = container.datastoresByIdentifier.values.first as! DefaultStore
    let owner = PersistentIdentifier.temporary(entityName: "Owner"), pet = PersistentIdentifier.temporary(entityName: "Pet")
    let rows = [DefaultSnapshot(persistentIdentifier: owner, values: ["name": .string("Ada"), "nick": nick.map { StoredValue.string($0) } ?? .null, "pets": .refs([pet])]),
                DefaultSnapshot(persistentIdentifier: pet, values: ["name": .string("Rex"), "owner": .ref(owner)])]
    let saved = try store.save(DataStoreSaveChangesRequest(inserted: rows, updated: [], deleted: [], editingState: EditingState()))
    return (container, saved.remappedIdentifiers[owner]!, saved.remappedIdentifiers[pet]!)
}

func same(_ models: [any PersistentModel], _ expected: [any PersistentModel]) -> Bool {
    Set(models.map { ObjectIdentifier($0) }) == Set(expected.map { ObjectIdentifier($0) }) && models.count == expected.count
}
func pending(_ context: ModelContext, inserted: [any PersistentModel] = [], changed: [any PersistentModel] = [], deleted: [any PersistentModel] = []) -> Bool {
    same(context.insertedModelsArray, inserted) && same(context.changedModelsArray, changed) && same(context.deletedModelsArray, deleted)
        && context.hasChanges == !(inserted.isEmpty && changed.isEmpty && deleted.isEmpty)
}
func host(_ model: some PersistentModel) -> AnyObject? { (model.persistentBackingData as? any HostedBackingData)?.host }

// Cases that must trap, each run in a process of its own.
let traps = [
    "foreign-insert": "of another context cannot be inserted",
    "foreign-relationship": "of another context cannot be inserted",
    "foreign-delete": "of another context cannot be deleted",
    "outside-schema": "is not in the schema",
    "saved-again": "was read from a store cannot be inserted",
    "missing-read": "has the identifier this model was made for",
    "missing-insert": "was read from a store cannot be inserted",
]
func trap(_ name: String) throws {
    let container = try memory()
    let context = ModelContext(container), other = ModelContext(container)
    let owner = Owner("Ada")
    switch name {
    case "foreign-insert":
        context.insert(owner)
        other.insert(owner)
    case "foreign-relationship":
        context.insert(owner)
        let pet = Pet("Rex")
        other.insert(pet)
        pet.owner = owner
    case "foreign-delete":
        context.insert(owner)
        other.delete(owner)
    case "outside-schema":
        context.insert(Stranger(backingData: Stranger.createBackingData()))
    case "saved-again":
        let rows = try seeded()
        let reading = ModelContext(rows.container)
        let saved = reading.model(for: rows.owner) as! Owner
        reading.reset()
        reading.insert(saved)
    case "missing-read":
        print((context.model(for: owner.persistentModelID) as! Owner).name)
    case "missing-insert":
        context.insert(context.model(for: owner.persistentModelID) as! Owner)
    default:
        break
    }
}
if CommandLine.arguments.count == 2 {
    try trap(CommandLine.arguments[1])
    exit(0)
}

func trapping() throws {
    for (name, message) in traps.sorted(by: { $0.key < $1.key }) {
        let child = Process(), errors = Pipe()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = [name]
        child.standardError = errors
        try child.run()
        let said = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        child.waitUntilExit()
        check(child.terminationReason == .uncaughtSignal && said.contains(message), "\(name) traps")
    }
}

func editing() throws {
    let container = try memory()
    let context = ModelContext(container), other = ModelContext(container)
    check(pending(context), "a new context has no changes")
    let identifier = context.editingState.id
    check(context.editingState.id == identifier && other.editingState.id != identifier, "each context keeps its own editing state")
    check(context.author == nil && context.editingState.author == nil, "with no author")
    context.author = "ada"
    check(context.editingState.author == "ada" && context.author == "ada" && context.editingState.id == identifier, "the author is in the editing state")
    let given = EditingState(author: "bob")
    context.editingState = given
    check(context.editingState.id == given.id && context.author == "bob", "an editing state can be set")
}

func inserting() throws {
    let context = ModelContext(try memory())
    let owner = Owner("Ada")
    let identifier = owner.persistentModelID
    context.insert(owner)
    check(pending(context, inserted: [owner]) && host(owner) === context, "an inserted model is pending and held")
    check(owner.persistentModelID == identifier && identifier.storeIdentifier == nil, "it keeps its temporary identifier")
    let registered: Owner? = context.registeredModel(for: identifier)
    check(registered === owner && context.model(for: identifier) as? Owner === owner, "and is found by it, as the same instance")
    check((context.registeredModel(for: identifier) as Pet?) == nil, "but not as another type")
    context.insert(owner)
    check(pending(context, inserted: [owner]), "inserting it twice changes nothing")
    owner.name = "Grace"
    check(pending(context, inserted: [owner]), "an edit of an inserted model is not a change of a saved one")

    let pet = Pet("Rex")
    owner.pets = [pet]
    check(pending(context, inserted: [owner, pet]), "a model assigned to a to-many of a held one is inserted")
    let second = Owner("Bob")
    pet.owner = second
    check(pending(context, inserted: [owner, pet, second]), "and one assigned to a to-one")

    let graph = ModelContext(try memory())
    let root = Owner("root"), child = Pet("child"), far = Owner("far"), last = Pet("last")
    root.pets = [child]
    child.owner = far
    far.pets = [last]
    last.owner = root
    let weakly = Owner("unrelated")
    graph.insert(root)
    check(pending(graph, inserted: [root, child, far, last]) && host(weakly) == nil, "insert takes the whole graph, cycles included")

    weak var held: Owner?
    autoreleasepool {
        let owner = Owner("kept")
        held = owner
        context.insert(owner)
    }
    check(held != nil, "a pending insert is kept")
}

func deletingInserted() throws {
    let container = try memory()
    let context = ModelContext(container)
    let owner = Owner("Ada"), pet = Pet("Rex")
    owner.pets = [pet]
    context.insert(owner)
    context.delete(pet)
    check(pending(context, inserted: [owner]) && host(pet) == nil, "deleting an unsaved insert drops it")
    check((context.registeredModel(for: pet.persistentModelID) as Pet?) == nil, "and it is no longer registered")
    owner.name = "Grace"
    check(pending(context, inserted: [owner]), "a later edit of another property does not insert it again")
    context.delete(pet)
    check(pending(context, inserted: [owner]), "deleting a model no context holds does nothing")
    context.insert(pet)
    check(pending(context, inserted: [owner, pet]), "it can be inserted again")
    context.delete(owner)
    check(pending(context, inserted: [pet]), "the models inserted with another stay when it is dropped")

    let orphan = Owner("orphan")
    autoreleasepool { ModelContext(container).insert(orphan) }
    check(host(orphan) == nil, "a released context holds nothing")
    context.insert(orphan)
    check(pending(context, inserted: [pet, orphan]), "its unsaved model can be inserted elsewhere")
}

func looking() throws {
    let rows = try seeded()
    let context = ModelContext(rows.container)
    check((context.registeredModel(for: rows.owner) as Owner?) == nil, "nothing is registered before it is asked for")
    let owner = context.model(for: rows.owner) as! Owner
    check(owner.name == "Ada" && owner.nick == "A" && owner.persistentModelID == rows.owner, "model(for:) reads the stored row")
    check(context.model(for: rows.owner) as? Owner === owner && (context.registeredModel(for: rows.owner) as Owner?) === owner, "and gives one instance")
    let pet = owner.pets[0]
    check(pet.name == "Rex" && context.model(for: rows.pet) as? Pet === pet && pet.owner === owner, "relationships lead to the same instances")
    context.insert(owner)
    check(pending(context), "reading changes nothing, nor does inserting a saved model")
    check(ModelContext(rows.container).model(for: rows.owner) as? Owner !== owner, "another context has its own instance")

    let unknown = try PersistentIdentifier.identifier(for: rows.owner.storeIdentifier!, entityName: "Owner", primaryKey: Int64(999))
    check(context.model(for: unknown).persistentModelID == unknown, "an unknown identifier still gives a model")
    check((context.registeredModel(for: unknown) as Owner?) == nil, "which is not registered")

    weak var released: Owner?
    let fresh = ModelContext(rows.container)
    autoreleasepool {
        let owner = fresh.model(for: rows.owner) as! Owner
        released = owner
        check(owner.pets.count == 1 && owner.pets[0].owner != nil, "a clean model reads its relationships")
    }
    check(released == nil, "a clean model is released")
    check((fresh.registeredModel(for: rows.owner) as Owner?) == nil && (fresh.model(for: rows.owner) as! Owner).name == "Ada", "and read again when asked for")
}

func changing() throws {
    let rows = try seeded()
    let context = ModelContext(rows.container)
    weak var held: Owner?
    autoreleasepool {
        let owner = context.model(for: rows.owner) as! Owner
        held = owner
        owner.name = "Grace"
        check(pending(context, changed: [owner]), "an edit of a saved model is a change")
    }
    check(held != nil, "a changed model is kept")

    let pet = context.model(for: rows.pet) as! Pet
    let owner = held!
    context.delete(owner)
    context.delete(owner)
    check(pending(context, deleted: [owner]), "a deleted model is no longer a changed one")
    check((context.registeredModel(for: rows.owner) as Owner?) === owner, "it stays registered until the save")
    owner.nick = "B"
    check(pending(context, deleted: [owner]), "editing it does not make it changed")
    context.insert(owner)
    check(pending(context, changed: [owner]) && owner.nick == "B", "inserting it undoes the delete and keeps the edits")
    context.delete(pet)
    context.insert(pet)
    check(pending(context, changed: [owner]), "a model without edits comes back clean")
}

func rollingBack() throws {
    let rows = try seeded()
    let container = rows.container
    let context = ModelContext(container)
    let owner = context.model(for: rows.owner) as! Owner
    let pet = context.model(for: rows.pet) as! Pet
    owner.name = "Grace"
    owner.nick = nil
    owner.pets = []
    pet.owner = nil
    let added = Owner("new")
    context.insert(added)
    check(pending(context, inserted: [added], changed: [owner, pet]), "edits and an insert are pending")
    let sets = (owner.nameSets, owner.nickSets, owner.petsSets, pet.ownerSets)
    context.rollback()
    check(pending(context), "rollback leaves no change")
    check(owner.name == "Ada" && owner.nick == "A", "attributes have their stored values")
    check(owner.pets.count == 1 && owner.pets.first === pet && pet.owner === owner, "and relationships")
    check(owner.nameSets == sets.0 + 1 && owner.nickSets == sets.1 + 1 && owner.petsSets == sets.2 + 1 && pet.ownerSets == sets.3 + 1,
        "each reverted property is set once through the model")
    check(host(added) == nil && added.name == "new" && (context.registeredModel(for: added.persistentModelID) as Owner?) == nil, "a rolled back insert is forgotten")
    let other = ModelContext(container)
    other.insert(added)
    check(pending(other, inserted: [added]), "and can be inserted elsewhere")
    owner.name = "Edith"
    check(pending(context, changed: [owner]), "an edit after rollback is a change again")

    context.delete(owner)
    context.delete(pet)
    context.rollback()
    check(pending(context) && owner.name == "Ada", "rollback takes back deletes and the edits made before them")
    check((context.registeredModel(for: rows.owner) as Owner?) === owner, "the model is the same instance")

    let empty = try seeded(nick: nil)
    let reading = ModelContext(empty.container)
    let unnamed = reading.model(for: empty.owner) as! Owner
    unnamed.nick = "set"
    let lone = reading.model(for: empty.pet) as! Pet
    lone.owner = nil
    reading.rollback()
    check(unnamed.nick == nil && lone.owner === unnamed, "a stored nil comes back")

    weak var first: Owner?
    weak var second: Pet?
    let cycle = ModelContext(container)
    autoreleasepool {
        let owner = cycle.model(for: rows.owner) as! Owner
        let pet = cycle.model(for: rows.pet) as! Pet
        first = owner
        second = pet
        owner.pets = [pet]
        pet.owner = owner
    }
    check(first != nil && second != nil, "changed models are kept")
    cycle.rollback()
    check(first == nil && second == nil, "and released after rollback, though they refer to each other")
}

func resetting() throws {
    let rows = try seeded()
    let context = ModelContext(rows.container)
    let owner = context.model(for: rows.owner) as! Owner
    let pet = context.model(for: rows.pet) as! Pet
    owner.name = "Grace"
    context.delete(pet)
    let added = Owner("new")
    context.insert(added)
    let sets = owner.nameSets
    context.reset()
    check(pending(context) && owner.name == "Ada" && owner.nameSets == sets + 1, "reset rolls back")
    check((context.registeredModel(for: rows.owner) as Owner?) == nil && (context.registeredModel(for: rows.pet) as Pet?) == nil, "and forgets every model")
    check(host(owner) == nil && host(pet) == nil && host(added) == nil, "which the context no longer holds")
    owner.name = "Edith"
    check(pending(context), "an edit of one is no change")
    check(context.model(for: rows.owner) as? Owner !== owner, "the next lookup gives a new instance")
}

func custom() throws {
    calls = []
    let schema = Schema([Owner.self])
    let container = try ModelContainer(for: schema, configurations: [CustomConfiguration(name: "c")])
    weak var store = container.datastoresByIdentifier["custom-store"] as? CustomStore
    let identifier = try PersistentIdentifier.identifier(for: "custom-store", entityName: "Owner", primaryKey: 1)
    store!.rows[identifier] = DefaultSnapshot(persistentIdentifier: identifier, values: ["name": .string("Kept"), "nick": .null, "pets": .refs([])])
    var state = UUID()
    try autoreleasepool {
        let context = ModelContext(container)
        state = context.editingState.id
        check(calls.map { $0.0 } == ["initialize"] && calls[0].1 == state, "a new context announces its editing state to the store")
        context.author = "ada"
        check((context.model(for: identifier) as! Owner).name == "Kept", "a custom store's cached snapshot makes a model")
        check(calls.last?.0 == "cached" && calls.last?.1 == state && calls.last?.2 == "ada", "asked with the context's editing state")
    }
    check(calls.last?.0 == "invalidate" && calls.last?.1 == state, "a released context invalidates it")

    let context = ModelContext(container)
    container.invalidate()
    check(store == nil, "a context does not keep an invalidated container's stores")
    check(context.container === container, "and still has its container")
}

do {
    try editing()
    try inserting()
    try deletingInserted()
    try looking()
    try changing()
    try rollingBack()
    try resetting()
    try custom()
    try trapping()
} catch {
    check(false, "unexpected error: \(error)")
}
if failures == 0 { print("PASS: \(marker)") } else { print("FAILED: \(failures) checks"); exit(1) }
