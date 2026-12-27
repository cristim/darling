// Public-API probe of batch delete, container configurations and name lengths. Prints only its own labels.
import Foundation
import SwiftData

@Model final class ReqNullifyInvP {
	var name: String = "p"
	@Relationship(deleteRule: .nullify, inverse: \ReqNullifyInvK.parent) var kids: [ReqNullifyInvK] = []
	init() {}
}
@Model final class ReqNullifyInvK {
	var name: String = "k"
	var parent: ReqNullifyInvP
	init(_ parent: ReqNullifyInvP) { self.parent = parent }
}
func ReqNullifyInv(_ side: String, _ disk: Bool) throws {
	try run(Schema([ReqNullifyInvP.self, ReqNullifyInvK.self]), disk, side, ReqNullifyInvP.self, ReqNullifyInvK.self, make: { context in
		let p = ReqNullifyInvP(); context.insert(p); context.insert(ReqNullifyInvK(p))
	}, parents: { try $0.fetch(FetchDescriptor<ReqNullifyInvP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<ReqNullifyInvK>()).map { kid in kid.parent.name == "p" ? "there" : "other" } })
}

@Model final class ReqNullifyBareP {
	var name: String = "p"
	@Relationship(deleteRule: .nullify) var kids: [ReqNullifyBareK] = []
	init() {}
}
@Model final class ReqNullifyBareK {
	var name: String = "k"
	var parent: ReqNullifyBareP
	init(_ parent: ReqNullifyBareP) { self.parent = parent }
}
func ReqNullifyBare(_ side: String, _ disk: Bool) throws {
	try run(Schema([ReqNullifyBareP.self, ReqNullifyBareK.self]), disk, side, ReqNullifyBareP.self, ReqNullifyBareK.self, make: { context in
		let p = ReqNullifyBareP(); context.insert(p); context.insert(ReqNullifyBareK(p))
	}, parents: { try $0.fetch(FetchDescriptor<ReqNullifyBareP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<ReqNullifyBareK>()).map { kid in kid.parent.name == "p" ? "there" : "other" } })
}

@Model final class ReqCascadeInvP {
	var name: String = "p"
	@Relationship(deleteRule: .cascade, inverse: \ReqCascadeInvK.parent) var kids: [ReqCascadeInvK] = []
	init() {}
}
@Model final class ReqCascadeInvK {
	var name: String = "k"
	var parent: ReqCascadeInvP
	init(_ parent: ReqCascadeInvP) { self.parent = parent }
}
func ReqCascadeInv(_ side: String, _ disk: Bool) throws {
	try run(Schema([ReqCascadeInvP.self, ReqCascadeInvK.self]), disk, side, ReqCascadeInvP.self, ReqCascadeInvK.self, make: { context in
		let p = ReqCascadeInvP(); context.insert(p); context.insert(ReqCascadeInvK(p))
	}, parents: { try $0.fetch(FetchDescriptor<ReqCascadeInvP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<ReqCascadeInvK>()).map { kid in kid.parent.name == "p" ? "there" : "other" } })
}

@Model final class ReqCascadeBareP {
	var name: String = "p"
	@Relationship(deleteRule: .cascade) var kids: [ReqCascadeBareK] = []
	init() {}
}
@Model final class ReqCascadeBareK {
	var name: String = "k"
	var parent: ReqCascadeBareP
	init(_ parent: ReqCascadeBareP) { self.parent = parent }
}
func ReqCascadeBare(_ side: String, _ disk: Bool) throws {
	try run(Schema([ReqCascadeBareP.self, ReqCascadeBareK.self]), disk, side, ReqCascadeBareP.self, ReqCascadeBareK.self, make: { context in
		let p = ReqCascadeBareP(); context.insert(p); context.insert(ReqCascadeBareK(p))
	}, parents: { try $0.fetch(FetchDescriptor<ReqCascadeBareP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<ReqCascadeBareK>()).map { kid in kid.parent.name == "p" ? "there" : "other" } })
}

@Model final class OptNullifyInvP {
	var name: String = "p"
	@Relationship(deleteRule: .nullify, inverse: \OptNullifyInvK.parent) var kids: [OptNullifyInvK] = []
	init() {}
}
@Model final class OptNullifyInvK {
	var name: String = "k"
	var parent: OptNullifyInvP?
	init() {}
}
func OptNullifyInv(_ side: String, _ disk: Bool) throws {
	try run(Schema([OptNullifyInvP.self, OptNullifyInvK.self]), disk, side, OptNullifyInvP.self, OptNullifyInvK.self, make: { context in
		let p = OptNullifyInvP(); context.insert(p); let k = OptNullifyInvK(); context.insert(k); p.kids = [k]
	}, parents: { try $0.fetch(FetchDescriptor<OptNullifyInvP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<OptNullifyInvK>()).map { kid in kid.parent == nil ? "nil" : (kid.parent!.name == "p" ? "there" : "other") } })
}

@Model final class OptNullifyBareP {
	var name: String = "p"
	@Relationship(deleteRule: .nullify) var kids: [OptNullifyBareK] = []
	init() {}
}
@Model final class OptNullifyBareK {
	var name: String = "k"
	var parent: OptNullifyBareP?
	init() {}
}
func OptNullifyBare(_ side: String, _ disk: Bool) throws {
	try run(Schema([OptNullifyBareP.self, OptNullifyBareK.self]), disk, side, OptNullifyBareP.self, OptNullifyBareK.self, make: { context in
		let p = OptNullifyBareP(); context.insert(p); let k = OptNullifyBareK(); context.insert(k); p.kids = [k]
	}, parents: { try $0.fetch(FetchDescriptor<OptNullifyBareP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<OptNullifyBareK>()).map { kid in kid.parent == nil ? "nil" : (kid.parent!.name == "p" ? "there" : "other") } })
}

@Model final class OptCascadeInvP {
	var name: String = "p"
	@Relationship(deleteRule: .cascade, inverse: \OptCascadeInvK.parent) var kids: [OptCascadeInvK] = []
	init() {}
}
@Model final class OptCascadeInvK {
	var name: String = "k"
	var parent: OptCascadeInvP?
	init() {}
}
func OptCascadeInv(_ side: String, _ disk: Bool) throws {
	try run(Schema([OptCascadeInvP.self, OptCascadeInvK.self]), disk, side, OptCascadeInvP.self, OptCascadeInvK.self, make: { context in
		let p = OptCascadeInvP(); context.insert(p); let k = OptCascadeInvK(); context.insert(k); p.kids = [k]
	}, parents: { try $0.fetch(FetchDescriptor<OptCascadeInvP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<OptCascadeInvK>()).map { kid in kid.parent == nil ? "nil" : (kid.parent!.name == "p" ? "there" : "other") } })
}

@Model final class OptCascadeBareP {
	var name: String = "p"
	@Relationship(deleteRule: .cascade) var kids: [OptCascadeBareK] = []
	init() {}
}
@Model final class OptCascadeBareK {
	var name: String = "k"
	var parent: OptCascadeBareP?
	init() {}
}
func OptCascadeBare(_ side: String, _ disk: Bool) throws {
	try run(Schema([OptCascadeBareP.self, OptCascadeBareK.self]), disk, side, OptCascadeBareP.self, OptCascadeBareK.self, make: { context in
		let p = OptCascadeBareP(); context.insert(p); let k = OptCascadeBareK(); context.insert(k); p.kids = [k]
	}, parents: { try $0.fetch(FetchDescriptor<OptCascadeBareP>()).map { "kids \($0.kids.count)" } },
		kids: { try $0.fetch(FetchDescriptor<OptCascadeBareK>()).map { kid in kid.parent == nil ? "nil" : (kid.parent!.name == "p" ? "there" : "other") } })
}

@Model final class LoneP {
	var name: String = "p"
	init() {}
}
@Model final class LoneK {
	var name: String = "k"
	var parent: LoneP
	init(_ parent: LoneP) { self.parent = parent }
}
func Lone(_ side: String, _ disk: Bool) throws {
	try run(Schema([LoneP.self, LoneK.self]), disk, side, LoneP.self, LoneK.self, make: { context in
		let p = LoneP(); context.insert(p); context.insert(LoneK(p))
	}, parents: { try $0.fetch(FetchDescriptor<LoneP>()).map { _ in "there" } },
		kids: { try $0.fetch(FetchDescriptor<LoneK>()).map { $0.parent.name == "p" ? "there" : "other" } })
}
@Model final class Node {
	var name: String
	var up: Node?
	@Relationship(deleteRule: .deny, inverse: \Node.up) var down: [Node] = []
	init(_ name: String) { self.name = name }
}
@Model final class Left {
	var name: String = "l"
	init() {}
}
@Model final class Right {
	var name: String = "r"
	init() {}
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
	return "other(code \((e as NSError).code))"
}
func temporary() -> URL {
	let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
	try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
	return url
}
func run<P: PersistentModel, K: PersistentModel>(_ schema: Schema, _ disk: Bool, _ side: String, _ p: P.Type, _ k: K.Type,
	make: (ModelContext) -> Void, parents: (ModelContext) throws -> [String], kids: (ModelContext) throws -> [String]) throws {
	let configuration = disk ? ModelConfiguration(schema: schema, url: temporary().appendingPathComponent("s.store"))
		: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
	let container = try ModelContainer(for: schema, configurations: [configuration])
	let context = ModelContext(container)
	context.autosaveEnabled = false
	make(context)
	do { try context.save() } catch { say("setup save threw", label(error)); return }
	do {
		if side == "parent" { try context.delete(model: p) } else { try context.delete(model: k) }
		say("delete returned")
	} catch { say("delete threw", label(error)) }
	let second = ModelContext(container)
	say("parents", (try? second.fetchCount(FetchDescriptor<P>())) ?? -1, "kids", (try? second.fetchCount(FetchDescriptor<K>())) ?? -1)
	say("reading kids")
	say("kidToOne", try kids(second))
	say("reading parents")
	say("parentSide", try parents(second))
}

func deny(_ which: String, _ disk: Bool) throws {
	let schema = Schema([Node.self])
	let configuration = disk ? ModelConfiguration(schema: schema, url: temporary().appendingPathComponent("s.store"))
		: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
	let container = try ModelContainer(for: schema, configurations: [configuration])
	let context = ModelContext(container)
	context.autosaveEnabled = false
	let a = Node("a"), b = Node("b"), c = Node("c")
	context.insert(a); context.insert(b); context.insert(c)
	b.up = a
	try context.save()
	do {
		switch which {
		case "all": try context.delete(model: Node.self)
		case "both": try context.delete(model: Node.self, where: #Predicate { $0.name != "c" })
		default: try context.delete(model: Node.self, where: #Predicate { $0.name == "a" })
		}
		say("delete returned")
	} catch { say("delete threw", label(error)) }
	say("rows", (try? ModelContext(container).fetchCount(FetchDescriptor<Node>())) ?? -1)
}

func configurations(_ which: String) {
	let left = Schema([Left.self]), right = Schema([Right.self])
	let first = temporary().appendingPathComponent("one.store"), other = temporary().appendingPathComponent("two.store")
	let pair: [ModelConfiguration]
	switch which {
	case "unnamed": pair = [ModelConfiguration(schema: left, url: first), ModelConfiguration(schema: right, url: other)]
	case "sameName": pair = [ModelConfiguration("n", schema: left, url: first), ModelConfiguration("n", schema: right, url: other)]
	case "sameURL": pair = [ModelConfiguration("m", schema: left, url: first), ModelConfiguration("n", schema: right, url: first)]
	default: pair = [ModelConfiguration("m", schema: left, url: first), ModelConfiguration("n", schema: right, url: other)]
	}
	do {
		let container = try ModelContainer(for: Schema([Left.self, Right.self]), configurations: pair)
		say("accepted configurations", container.configurations.count)
		let context = ModelContext(container)
		context.insert(Left()); context.insert(Right())
		try context.save()
		let second = ModelContext(container)
		say("left", try second.fetchCount(FetchDescriptor<Left>()), "right", try second.fetchCount(FetchDescriptor<Right>()))
	} catch { say("threw", label(error)) }
}

func lengths() {
	func named(_ n: String) -> String {
		do { try ModelConfiguration(n, isStoredInMemoryOnly: true).validate(); return "accepted" } catch { return label(error) }
	}
	for (unit, text) in [("combining", "e\u{301}"), ("family", "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}"), ("flag", "\u{1F1F7}\u{1F1F4}")] {
		let firstBad = (1...300).first { named(String(repeating: text, count: $0)) != "accepted" }
		say(unit, "scalarsEach", text.unicodeScalars.count, "utf16Each", text.utf16.count, "firstRejectedCharacters", firstBad ?? -1,
			firstBad.map { named(String(repeating: text, count: $0)) } ?? "")
	}
}


let families: [String: (String, Bool) throws -> Void] = ["ReqNullifyInv": ReqNullifyInv, "ReqNullifyBare": ReqNullifyBare, "ReqCascadeInv": ReqCascadeInv, "ReqCascadeBare": ReqCascadeBare, "OptNullifyInv": OptNullifyInv, "OptNullifyBare": OptNullifyBare, "OptCascadeInv": OptCascadeInv, "OptCascadeBare": OptCascadeBare, "Lone": Lone]

func run() throws {
	let args = CommandLine.arguments
	switch args[1] {
	case "configurations": configurations(args[2])
	case "lengths": lengths()
	case "deny": try deny(args[2], args[3] == "disk")
	default: try families[args[1]]!(args[2], args[3] == "disk")
	}
}
