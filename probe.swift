// Public-API probe of ModelContainer. Prints only its own labels, counts, case names and numbers.
import Foundation
import SwiftData

@Model final class A { var name: String; init(_ name: String) { self.name = name } }
@Model final class B { var name: String; init(_ name: String) { self.name = name } }
@Model final class Parent { var name: String; var child: Child?; init(_ name: String) { self.name = name } }
@Model final class Child { var name: String; init(_ name: String) { self.name = name } }

func say(_ items: Any...) { print("R", CommandLine.arguments.dropFirst().joined(separator: " "), items.map { "\($0)" }.joined(separator: " ")) }
func label(_ e: any Error) -> String {
	if let s = e as? SwiftDataError {
		let known: [(String, SwiftDataError)] = [("duplicateConfiguration", .duplicateConfiguration), ("configurationFileNameTooLong", .configurationFileNameTooLong),
			("configurationFileNameContainsInvalidCharacters", .configurationFileNameContainsInvalidCharacters),
			("configurationSchemaNotFoundInContainerSchema", .configurationSchemaNotFoundInContainerSchema),
			("modelValidationFailure", .modelValidationFailure), ("unknownSchema", .unknownSchema), ("loadIssueModelContainer", .loadIssueModelContainer),
			("backwardMigration", .backwardMigration), ("missingModelContext", .missingModelContext)]
		return "SwiftDataError." + (known.first { $0.1 == s }?.0 ?? "unlisted")
	}
	return "other(code \((e as NSError).code))"
}
let manager = FileManager.default
let dir: URL = {
	let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
	try! manager.createDirectory(at: url, withIntermediateDirectories: true)
	return url
}()
func file(_ n: String) -> URL { dir.appendingPathComponent(n + ".store") }
func there(_ url: URL) -> String {
	guard manager.fileExists(atPath: url.path) else { return "absent" }
	let size = (try? manager.attributesOfItem(atPath: url.path)[.size] as? Int) ?? -1
	return size == 0 ? "empty" : "nonempty"
}
func mem(_ name: String?, _ types: [any PersistentModel.Type]?) -> ModelConfiguration {
	ModelConfiguration(name, schema: types.map { Schema($0) }, isStoredInMemoryOnly: true)
}
func disk(_ name: String, _ types: [any PersistentModel.Type]?, _ n: String) -> ModelConfiguration {
	ModelConfiguration(name, schema: types.map { Schema($0) }, url: file(n))
}
let both = Schema([A.self, B.self])
func make(_ schema: Schema, _ c: [ModelConfiguration]) throws -> ModelContainer { try ModelContainer(for: schema, configurations: c) }
func context(_ c: ModelContainer) -> ModelContext { let x = ModelContext(c); x.autosaveEnabled = false; return x }
func count<T: PersistentModel>(_ c: ModelContext, _: T.Type) -> String { do { return "\(try c.fetchCount(FetchDescriptor<T>()))" } catch { return label(error) } }
func save(_ c: ModelContext) -> String { do { try c.save(); return "saved" } catch { return label(error) } }
func tryMake(_ tag: String, _ schema: Schema, _ configs: [ModelConfiguration]) -> ModelContainer? {
	do { let c = try make(schema, configs); say(tag, "init returned", "configurations", c.configurations.count, "entities", c.schema.entities.count); return c }
	catch { say(tag, "init threw", label(error)); return nil }
}
func insertBoth(_ container: ModelContainer, _ order: String) {
	let c = context(container)
	if order == "A" { c.insert(A("a")) } else if order == "B" { c.insert(B("b")) } else { c.insert(A("a")); c.insert(B("b")) }
	say("insert", order, save(c))
	let d = context(container)
	say("counts", "A", count(d, A.self), "B", count(d, B.self))
}

@MainActor func run() throws {
	defer { try? manager.removeItem(at: dir) }
	let which = CommandLine.arguments[1]
	switch which {
	case "memUnnamed": if let c = tryMake("", both, [mem(nil, [A.self]), mem(nil, [B.self])]) { insertBoth(c, "AB") }
	case "memNamed": if let c = tryMake("", both, [mem("one", [A.self]), mem("two", [B.self])]) { insertBoth(c, "AB") }
	case "memSameName": if let c = tryMake("", both, [mem("one", [A.self]), mem("one", [B.self])]) { insertBoth(c, "AB") }
	case "memShared": if let c = tryMake("", both, [mem("one", [A.self, B.self]), mem("two", [A.self])]) { insertBoth(c, "A"); insertBoth(c, "B") }
	case "diskShared":
		if let c = tryMake("", both, [disk("one", [A.self, B.self], "one"), disk("two", [A.self], "two")]) { insertBoth(c, "A") }
	case "emptyList":
		if let c = tryMake("", both, []) {
			for x in c.configurations { say("name", x.name, "memory", x.isStoredInMemoryOnly, "file", x.url.lastPathComponent) }
		}
	case "noConfig":
		let expected = URL.applicationSupportDirectory.appendingPathComponent("default.store")
		say("underHome", expected.path.hasPrefix(ProcessInfo.processInfo.environment["HOME"]!), "before", there(expected))
		let c = try ModelContainer(for: A.self)
		for x in c.configurations {
			say("name", x.name, "memory", x.isStoredInMemoryOnly, "tail", x.url.pathComponents.suffix(2).joined(separator: "/"),
				"underHome", x.url.path.hasPrefix(ProcessInfo.processInfo.environment["HOME"]!), "file", there(x.url), "schemaNil", x.schema == nil)
		}
	case "notSubset": _ = tryMake("", Schema([A.self]), [mem("one", [A.self]), mem("two", [B.self])])
	case "notSubsetOnly": _ = tryMake("", Schema([A.self]), [mem("one", [A.self, B.self])])
	case "uncovered": if let c = tryMake("", both, [mem("one", [A.self])]) { insertBoth(c, "A"); insertBoth(c, "B") }
	case "uncoveredDisk": if let c = tryMake("", both, [disk("one", [A.self], "one")]) { insertBoth(c, "B") }
	case "nilSchema":
		if let c = tryMake("", both, [mem("one", nil)]) {
			say("configurationSchema", c.configurations.first?.schema.map { "\($0.entities.count)" } ?? "nil")
			insertBoth(c, "AB")
		}
	case "order.nameSubset": _ = tryMake("", Schema([A.self]), [mem("a/b", [B.self])])
	case "order.subsetName": _ = tryMake("", Schema([A.self]), [mem("ok", [B.self]), mem("a/b", [A.self])])
	case "order.nameDuplicate": _ = tryMake("", both, [mem("x", [A.self]), mem("x", [A.self]), mem("a/b", [B.self])])
	case "order.subsetDuplicate": _ = tryMake("", Schema([A.self]), [mem("x", [A.self]), mem("x", [A.self]), mem("y", [B.self])])
	case "order.goodThenName":
		_ = tryMake("", both, [disk("one", [A.self], "one"), disk("a/b", [B.self], "two")]); say("first", there(file("one")))
	case "order.goodThenSubset":
		_ = tryMake("", Schema([A.self]), [disk("one", [A.self], "one"), disk("two", [B.self], "two")]); say("first", there(file("one")))
	case "order.goodThenJunk":
		try Data(repeating: 0x41, count: 8192).write(to: file("two"))
		_ = tryMake("", both, [disk("one", [A.self], "one"), disk("two", [B.self], "two")]); say("first", there(file("one")))
	case "order.junkName":
		try Data(repeating: 0x41, count: 8192).write(to: file("two"))
		_ = tryMake("", both, [disk("two", [A.self], "two"), disk("a/b", [B.self], "one")])
	case "erase.disk", "erase.memory", "deleteAll.disk", "deleteAll.memory":
		let onDisk = which.hasSuffix("disk")
		let container = try make(Schema([A.self]), [onDisk ? disk("one", [A.self], "one") : mem("one", [A.self])])
		let c = context(container)
		let item = A("seed")
		c.insert(item); try c.save()
		c.insert(A("pending"))
		if which.hasPrefix("erase") {
			do { try container.erase(); say("erase returned") } catch { say("erase threw", label(error)) }
		} else { container.deleteAllData(); say("deleteAll returned") }
		if onDisk { say("file", there(file("one"))) }
		say("oldContext", "rows", count(c, A.self), "hasChanges", c.hasChanges, "inserted", c.insertedModelsArray.count, "registered", (c.registeredModel(for: item.persistentModelID) as A?) != nil)
		say("newContext", "rows", count(context(container), A.self), "configurations", container.configurations.count)
		c.rollback()
		c.insert(A("after")); say("oldContext save", save(c))
		let d = context(container)
		d.insert(A("after2")); say("newContext save", save(d), "rows", count(context(container), A.self))
		if onDisk { say("file", there(file("one")), "reopened rows", count(context(try make(Schema([A.self]), [disk("one", [A.self], "one")])), A.self)) }
		say("oldModel read", item.name.count)
	case "main":
		let container = try make(Schema([A.self]), [mem("one", [A.self])])
		say("same", container.mainContext === container.mainContext, "mainAutosave", container.mainContext.autosaveEnabled,
			"otherAutosave", ModelContext(container).autosaveEnabled, "containerIsSame", container.mainContext.container === container)
	case "weak.otherContext":
		weak var weakContainer: ModelContainer?
		var held: ModelContext?
		autoreleasepool {
			let container = try! make(Schema([A.self]), [mem("one", [A.self])])
			weakContainer = container
			held = ModelContext(container)
		}
		say("contextKeepsContainer", weakContainer != nil, held != nil)
		held = nil
		say("afterRelease", weakContainer != nil)
	case "weak.mainContext":
		weak var weakContainer: ModelContainer?
		var held: ModelContext?
		autoreleasepool {
			let container = try! make(Schema([A.self]), [mem("one", [A.self])])
			weakContainer = container
			held = container.mainContext
		}
		say("mainContextKeepsContainer", weakContainer != nil, held != nil)
		held = nil
		RunLoop.current.run(until: Date().addingTimeInterval(0.5))
		say("afterRelease", weakContainer != nil)
	case "weak.container":
		var held: ModelContainer? = try make(Schema([A.self]), [mem("one", [A.self])])
		weak var weakContext: ModelContext?
		weak var weakMain: ModelContext?
		weak var weakContainer = held
		autoreleasepool {
			weakContext = ModelContext(held!)
			weakMain = held!.mainContext
		}
		RunLoop.current.run(until: Date().addingTimeInterval(0.5))
		say("containerKeepsOther", weakContext != nil, "containerKeepsMain", weakMain != nil)
		held = nil
		RunLoop.current.run(until: Date().addingTimeInterval(0.5))
		say("afterRelease", "container", weakContainer != nil, "main", weakMain != nil)
	case "after":
		let one = [disk("one", [A.self], "one")]
		let first = try make(Schema([A.self]), one), second = try make(Schema([A.self]), one)
		say("equalSelf", first == first, "equalOther", first == second, "migrationPlanNil", first.migrationPlan == nil)
		for x in first.configurations { say("name", x.name, "schemaEntities", x.schema?.entities.count ?? -1, "equalGiven", x == one[0]) }
		let third = try make(both, [mem("m", nil)])
		for x in third.configurations { say("nilGivenSchema", x.schema.map { "\($0.entities.count)" } ?? "nil") }
	case "plan":
		do {
			let c = try ModelContainer(for: Schema(versionedSchema: V1.self), migrationPlan: Plan.self, configurations: mem("m", nil))
			say("init returned", "planSet", c.migrationPlan != nil)
		} catch { say("init threw", label(error)) }
		do {
			_ = try ModelContainer(for: Schema([B.self]), migrationPlan: Plan.self, configurations: mem("m", nil))
			say("otherSchema returned")
		} catch { say("otherSchema threw", label(error)) }
	case "variadic":
		let c = try ModelContainer(for: Parent.self, configurations: mem("one", nil))
		say("entities", c.schema.entities.count)
		let d = try ModelContainer(for: Schema([Parent.self]), configurations: mem("one", [Parent.self]))
		say("schemaEntities", d.schema.entities.count, "configurationEntities", d.configurations.first?.schema?.entities.count ?? -1)
		let x = context(d); let p = Parent("p"); p.child = Child("c"); x.insert(p); say(save(x))
	default: say("unknown")
	}
}

enum V1: VersionedSchema {
	static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
	static var models: [any PersistentModel.Type] { [A.self] }
}
enum Plan: SchemaMigrationPlan {
	static var schemas: [any VersionedSchema.Type] { [V1.self] }
	static var stages: [MigrationStage] { [] }
}
