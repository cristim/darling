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
	let parts = which.split(separator: ".").map(String.init)
	switch parts[0] {
	case "shared":
		let wide = disk(parts[1] == "names" ? "zz" : "one", [A.self, B.self], "wide"), narrow = disk(parts[1] == "names" ? "aa" : "two", [A.self], "narrow")
		try autoreleasepool {
			let c = context(try make(both, parts[1] == "reversed" ? [narrow, wide] : [wide, narrow]))
			c.insert(A("a")); say("save", save(c))
		}
		say("wideRows", count(context(try make(both, [wide])), A.self))
		say("narrowRows", count(context(try make(Schema([A.self]), [narrow])), A.self))
	case "erase", "deleteAll", "invalidate":
		let onDisk = parts[1] != "memory"
		let configuration = onDisk ? disk("one", [A.self], "one") : mem("one", [A.self])
		let container = try make(Schema([A.self]), [configuration])
		say("stores", container.datastoresByIdentifier.count, "keyIsIdentifier", container.datastoresByIdentifier.allSatisfy { $0.key == $0.value.identifier })
		try autoreleasepool { let c = context(container); c.insert(A("seed")); try c.save() }
		var target = container
		if parts[1] == "readOnly" {
			target = try make(Schema([A.self]), [ModelConfiguration("one", schema: Schema([A.self]), url: file("one"), allowsSave: false)])
		}
		if parts[0] == "erase" { do { try target.erase(); say("returned") } catch { say("threw", label(error)) } }
		else if parts[0] == "deleteAll" { target.deleteAllData(); say("returned") }
		else { target.invalidate(); say("returned") }
		say("after", "stores", target.datastoresByIdentifier.count, "configurations", target.configurations.count, "schema", target.schema.entities.count)
		if onDisk { say("file", there(file("one")), "reopenedRows", count(context(try make(Schema([A.self]), [disk("one", [A.self], "one")])), A.self)) }
		if parts.count > 2 { do { try target.erase(); say("secondErase returned") } catch { say("secondErase threw", label(error)) } }
		say("new context next")
		let d = context(target)
		say("rows", count(d, A.self))
		d.insert(A("after")); say("save", save(d))
		say("rows", count(context(target), A.self))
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
