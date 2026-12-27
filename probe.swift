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
	let schema = Schema([Cascading.self, CascadeKid.self])
	func outcome(_ config: ModelConfiguration) -> String {
		do { try config.validate(); return "accepted" } catch { return label(error) }
	}
	func named(_ n: String) -> String { outcome(ModelConfiguration(n, schema: schema, isStoredInMemoryOnly: true)) }
	for (unit, text) in [("ascii", "n"), ("eacute", "\u{e9}"), ("emoji", "\u{1F600}")] {
		let firstBad = (1...600).first { named(String(repeating: text, count: $0)) != "accepted" }
		say("length", unit, "firstRejected", firstBad ?? -1, firstBad.map { named(String(repeating: text, count: $0)) } ?? "")
	}
	let bad = (0..<128).filter { named("a" + String(UnicodeScalar(UInt8($0))) + "b") != "accepted" }
	say("rejectedAsciiCodes", bad)
	say("leadingDot", named(".a"), "dot", named("."), "dotdot", named(".."), "fullwidthSolidus", named("a\u{ff0f}b"))
	say("urlColonFile", outcome(ModelConfiguration("ok", schema: schema, url: tmp.appendingPathComponent("a:b.store"))))
	say("urlLongFile", outcome(ModelConfiguration("ok", schema: schema, url: tmp.appendingPathComponent(String(repeating: "n", count: 300)))))
	say("urlBadName", outcome(ModelConfiguration("a:b", schema: schema, url: tmp.appendingPathComponent("ok.store"))))
	say("urlLongName", outcome(ModelConfiguration(String(repeating: "n", count: 400), schema: schema, url: tmp.appendingPathComponent("ok.store"))))
	say("urlDerivedColon", outcome(ModelConfiguration(schema: schema, url: tmp.appendingPathComponent("a:b.store"))))
	let derived = ModelConfiguration(schema: schema, url: tmp.appendingPathComponent("stem.store")).name
	say("derivedName", "isEmpty", derived.isEmpty, "isStem", derived == "stem", "isFileName", derived == "stem.store", "isDefault", derived == "default")
	say("longAndSlash", named("/" + String(repeating: "n", count: 400)))
}
