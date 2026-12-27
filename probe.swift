// Public-API probe of batch delete and ModelConfiguration.validate(). Prints only its own labels.
import Foundation
import SwiftData

@Model final class Cascading {
	var name: String
	@Relationship(deleteRule: .cascade, inverse: \CascadeKid.parent) var kids: [CascadeKid] = []
	init(_ name: String) { self.name = name }
}
@Model final class CascadeKid {
	var name: String
	var parent: Cascading?
	init(_ name: String) { self.name = name }
}
@Model final class Nullifying {
	var name: String
	@Relationship(deleteRule: .nullify, inverse: \NullKid.parent) var kids: [NullKid] = []
	init(_ name: String) { self.name = name }
}
@Model final class NullKid {
	var name: String
	var parent: Nullifying?
	init(_ name: String) { self.name = name }
}
@Model final class Denying {
	var name: String
	@Relationship(deleteRule: .deny, inverse: \DenyKid.parent) var kids: [DenyKid] = []
	init(_ name: String) { self.name = name }
}
@Model final class DenyKid {
	var name: String
	var parent: Denying?
	init(_ name: String) { self.name = name }
}

func say(_ items: Any...) { print("R", CommandLine.arguments.dropFirst().joined(separator: " "), items.map { "\($0)" }.joined(separator: " ")) }
func label(_ e: any Error) -> String {
	if let s = e as? SwiftDataError {
		let known: [(String, SwiftDataError)] = [("modelValidationFailure", .modelValidationFailure), ("unknownSchema", .unknownSchema),
			("loadIssueModelContainer", .loadIssueModelContainer), ("duplicateConfiguration", .duplicateConfiguration),
			("configurationFileNameContainsInvalidCharacters", .configurationFileNameContainsInvalidCharacters),
			("configurationFileNameTooLong", .configurationFileNameTooLong), ("configurationSchemaNotFoundInContainerSchema", .configurationSchemaNotFoundInContainerSchema)]
		return "SwiftDataError." + (known.first { $0.1 == s }?.0 ?? "unlisted")
	}
	if let d = e as? DataStoreError { return d == .unsupportedFeature ? "DataStoreError.unsupportedFeature" : "DataStoreError.other" }
	let n = e as NSError
	return "otherError(code \(n.code))"
}

func run() throws {
	let args = CommandLine.arguments
	if args[1] == "validate" { validate(args[2]); return }
	let container = try ModelContainer(for: Cascading.self, CascadeKid.self, Nullifying.self, NullKid.self, Denying.self, DenyKid.self,
		configurations: ModelConfiguration(isStoredInMemoryOnly: true))
	let context = ModelContext(container)
	context.autosaveEnabled = false
	func count<T: PersistentModel>(_ type: T.Type, _ c: ModelContext) -> Int { (try? c.fetchCount(FetchDescriptor<T>())) ?? -1 }
	func report(_ step: String, _ parents: Int, _ kids: Int, _ other: (Int, Int)) {
		say(step, "parents", parents, "kids", kids, "elsewhereParents", other.0, "elsewhereKids", other.1)
	}
	func check<P: PersistentModel, K: PersistentModel>(_ p: P.Type, _ k: K.Type, _ predicate: Predicate<P>?) {
		func state(_ step: String) {
			let second = ModelContext(container)
			report(step, count(p, context), count(k, context), (count(p, second), count(k, second)))
		}
		state("start")
		do { try context.delete(model: p, where: predicate); say("delete returned") } catch { say("delete threw", label(error)) }
		state("afterDelete")
		say("hasChanges", context.hasChanges)
		do { try context.save(); say("save returned") } catch { say("save threw", label(error)) }
		state("afterSave")
	}
	switch args[1] {
	case "cascade", "cascadeWhere":
		let a = Cascading("a"), b = Cascading("b")
		context.insert(a); context.insert(b)
		a.kids = [CascadeKid("a1"), CascadeKid("a2")]; b.kids = [CascadeKid("b1")]
		try context.save()
		check(Cascading.self, CascadeKid.self, args[1] == "cascade" ? nil : #Predicate<Cascading> { $0.name == "a" })
	case "nullify":
		let a = Nullifying("a")
		context.insert(a)
		a.kids = [NullKid("a1")]
		try context.save()
		check(Nullifying.self, NullKid.self, nil)
		let kids = try ModelContext(container).fetch(FetchDescriptor<NullKid>())
		say("kidParentNil", kids.map { $0.parent == nil })
	case "deny":
		let a = Denying("a"), b = Denying("b")
		context.insert(a); context.insert(b)
		a.kids = [DenyKid("a1")]
		try context.save()
		check(Denying.self, DenyKid.self, nil)
	default: say("unknown case")
	}
}

func validate(_ name: String) {
	let tmp = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
	try? FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
	let junk = tmp.appendingPathComponent("junk.store")
	try? Data("not a store".utf8).write(to: junk)
	let schema = Schema([Cascading.self, CascadeKid.self])
	let config: ModelConfiguration
	switch name {
	case "default": config = ModelConfiguration()
	case "memory": config = ModelConfiguration(isStoredInMemoryOnly: true)
	case "memorySchema": config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
	case "memoryReadOnly": config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, allowsSave: false)
	case "emptyName": config = ModelConfiguration("", schema: schema)
	case "slashName": config = ModelConfiguration("a/b", schema: schema)
	case "colonName": config = ModelConfiguration("a:b", schema: schema)
	case "longName": config = ModelConfiguration(String(repeating: "n", count: 400), schema: schema)
	case "longNameMemory": config = ModelConfiguration(String(repeating: "n", count: 400), schema: schema, isStoredInMemoryOnly: true)
	case "missingDirectory": config = ModelConfiguration(schema: schema, url: tmp.appendingPathComponent("no/such/x.store"))
	case "unwritableDirectory": config = ModelConfiguration(schema: schema, url: URL(fileURLWithPath: "/System/x.store"))
	case "urlIsDirectory": config = ModelConfiguration(schema: schema, url: tmp)
	case "junkFile": config = ModelConfiguration(schema: schema, url: junk)
	case "missingReadOnly": config = ModelConfiguration(schema: schema, url: tmp.appendingPathComponent("none.store"), allowsSave: false)
	case "noGroupEntitlement": config = ModelConfiguration(schema: schema, groupContainer: .identifier("group.example.none"))
	case "noCloudEntitlement": config = ModelConfiguration(schema: schema, cloudKitDatabase: .private("iCloud.example.none"))
	case "httpURL": config = ModelConfiguration(schema: schema, url: URL(string: "https://example.invalid/x.store")!)
	default: say("unknown case"); return
	}
	do { try config.validate(); say("accepted") } catch { say("rejected", label(error)) }
}
