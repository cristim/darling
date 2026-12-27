// A store of our own that forwards to DefaultStore and prints what it is asked for and what it answers.
import Foundation
import SwiftData

struct SpyConfiguration: DataStoreConfiguration {
	typealias Store = SpyStore
	var name: String
	var schema: Schema?
}

var spyLog = false

final class SpyStore: DataStore {
	typealias Configuration = SpyConfiguration
	typealias Snapshot = DefaultSnapshot
	let configuration: SpyConfiguration
	let inner: DefaultStore
	var identifier: String { inner.identifier }
	var schema: Schema { inner.schema }
	init(_ configuration: SpyConfiguration, migrationPlan: (any SchemaMigrationPlan.Type)?) throws {
		self.configuration = configuration
		say("step", "storeInit schema=\(configuration.schema != nil)")
		let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".store")
		let made: ModelConfiguration
		switch CommandLine.arguments[3] {
		case "url": made = ModelConfiguration(schema: configuration.schema, url: url)
		case "types": made = ModelConfiguration(for: Item.self, Owner.self, isStoredInMemoryOnly: true)
		default:
			_ = try ModelContainer(for: Item.self, Owner.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
			made = ModelConfiguration(schema: configuration.schema, url: url)
		}
		inner = try DefaultStore(made, migrationPlan: migrationPlan)
	}
	private func seen<T>(_ d: FetchDescriptor<T>) -> String {
		"limit=\(d.fetchLimit.map(String.init) ?? "nil") offset=\(d.fetchOffset.map(String.init) ?? "nil") include=\(d.includePendingChanges) predicate=\(d.predicate != nil) sorts=\(d.sortBy.count) prefetch=\(d.relationshipKeyPathsForPrefetching.count)"
	}
	func fetch<T: PersistentModel>(_ request: DataStoreFetchRequest<T>) throws -> DataStoreFetchResult<T, DefaultSnapshot> {
		do {
			let result: DataStoreFetchResult<T, DefaultSnapshot> = try inner.fetch(request)
			if spyLog {
				let related = result.relatedSnapshots.keys.map { $0.entityName }.sorted().joined(separator: ",")
				let fetched = result.fetchedSnapshots.map { $0.persistentIdentifier }
				say("storeFetch", "\(seen(request.descriptor)) -> fetched=\(fetched.count) related=[\(related)] relatedHoldsFetched=\(fetched.contains { result.relatedSnapshots[$0] != nil })")
			}
			return result
		} catch { if spyLog { say("storeFetch", "\(seen(request.descriptor)) -> \(label(error))") }; throw error }
	}
	func fetchCount<T: PersistentModel>(_ request: DataStoreFetchRequest<T>) throws -> Int {
		let n = try inner.fetchCount(request)
		if spyLog { say("storeCount", "\(seen(request.descriptor)) -> \(n)") }
		return n
	}
	func fetchIdentifiers<T: PersistentModel>(_ request: DataStoreFetchRequest<T>) throws -> [PersistentIdentifier] {
		do {
			let ids = try inner.fetchIdentifiers(request)
			if spyLog { say("storeIdentifiers", "\(seen(request.descriptor)) -> \(ids.count)") }
			return ids
		} catch { if spyLog { say("storeIdentifiers", "\(seen(request.descriptor)) -> \(label(error))") }; throw error }
	}
	func save(_ request: DataStoreSaveChangesRequest<DefaultSnapshot>) throws -> DataStoreSaveChangesResult<DefaultSnapshot> {
		say("step", "save inserted=\(request.inserted.count) updated=\(request.updated.count)")
		return try inner.save(request)
	}
	func erase() throws { try inner.erase() }
	func initializeState(for editingState: EditingState) { inner.initializeState(for: editingState) }
	func invalidateState(for editingState: EditingState) { inner.invalidateState(for: editingState) }
	func cachedSnapshots(for ids: [PersistentIdentifier], editingState: EditingState) throws -> [PersistentIdentifier: DefaultSnapshot] {
		try inner.cachedSnapshots(for: ids, editingState: editingState)
	}
}

func spy() throws {
	say("step", "schema")
	let schema = Schema([Item.self, Owner.self])
	let container = try ModelContainer(for: schema, configurations: [SpyConfiguration(name: "spy", schema: schema)])
	say("step", "container")
	let writer = ModelContext(container)
	writer.autosaveEnabled = false
	let amy = Owner("amy")
	writer.insert(amy)
	for t in ["a", "b", "c"] { let item = Item(t); writer.insert(item); item.owner = amy }
	say("step", "inserted")
	try writer.save()
	spyLog = true
	say("step", "saved")
	func fresh() -> ModelContext { let c = ModelContext(container); c.autosaveEnabled = false; return c }
	var d = FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.tag)])
	say("case", "plain"); _ = tags(fresh(), d)
	d.relationshipKeyPathsForPrefetching = [\Item.owner]
	say("case", "prefetchOne"); _ = tags(fresh(), d)
	var o = FetchDescriptor<Owner>(); o.relationshipKeyPathsForPrefetching = [\Owner.items]
	say("case", "prefetchMany"); _ = try fresh().fetch(o)
	say("case", "plainOwner"); _ = try fresh().fetch(FetchDescriptor<Owner>())
	d = FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.tag)]); d.fetchLimit = 2; d.fetchOffset = 2
	say("case", "window"); say("count", count(fresh(), d)); _ = ids(fresh(), d)
	let dirty = fresh()
	dirty.insert(Item("n"))
	say("case", "pendingWindow"); say("tags", tags(dirty, d)); say("count", count(dirty, d))
	do { say("ids", String(try dirty.fetchIdentifiers(d).count)) } catch { say("ids", label(error)) }
}
