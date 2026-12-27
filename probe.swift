// Public-API probe of how SwiftData fetches. Prints only its own labels and the values it stored.
import Foundation
import SwiftData

@Model final class Owner {
	var name: String
	var age: Int?
	@Relationship(inverse: \Item.owner) var items: [Item] = []
	init(_ name: String, age: Int? = nil) { self.name = name; self.age = age }
}
@Model final class Item {
	var tag: String
	var name: String
	var nick: String?
	var score: Int?
	var rank: Int
	var owner: Owner?
	@Transient var temp: Int = 0
	var upper: String { name.uppercased() }
	init(_ tag: String, name: String = "", nick: String? = nil, score: Int? = nil, rank: Int = 0) {
		self.tag = tag; self.name = name; self.nick = nick; self.score = score; self.rank = rank
	}
}

@Model final class Mate {
	var name: String
	init(_ name: String) { self.name = name }
}
@Model final class Holder {
	var name: String
	var mate: Mate
	init(_ name: String, mate: Mate) { self.name = name; self.mate = mate }
}

func label(_ e: any Error) -> String {
	if let s = e as? SwiftDataError {
		let known: [(String, SwiftDataError)] = [("unsupportedPredicate", .unsupportedPredicate), ("unsupportedKeyPath", .unsupportedKeyPath),
			("unsupportedSortDescriptor", .unsupportedSortDescriptor), ("includePendingChangesWithBatchSize", .includePendingChangesWithBatchSize),
			("sortingPendingChangesWithIdentifiers", .sortingPendingChangesWithIdentifiers), ("modelValidationFailure", .modelValidationFailure),
			("unknownSchema", .unknownSchema), ("loadIssueModelContainer", .loadIssueModelContainer), ("missingModelContext", .missingModelContext)]
		return "SwiftDataError." + (known.first { $0.1 == s }?.0 ?? "unlisted")
	}
	if let d = e as? DataStoreError {
		switch d {
		case .unsupportedFeature: return "DataStoreError.unsupportedFeature"
		case .preferInMemoryFilter: return "DataStoreError.preferInMemoryFilter"
		case .preferInMemorySort: return "DataStoreError.preferInMemorySort"
		case .invalidPredicate: return "DataStoreError.invalidPredicate"
		@unknown default: return "DataStoreError.unlisted"
		}
	}
	return "otherError"
}

let args = CommandLine.arguments
let onDisk = args.count > 2 && args[2] == "disk"
func open() throws -> ModelContext {
	let config: ModelConfiguration
	if onDisk {
		let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".store")
		config = ModelConfiguration(url: url)
	} else {
		config = ModelConfiguration(isStoredInMemoryOnly: true)
	}
	let context = ModelContext(try ModelContainer(for: Item.self, Owner.self, configurations: config))
	context.autosaveEnabled = false
	return context
}
func say(_ key: String, _ value: String) { print("R \(args[1])\(onDisk ? ".disk" : "") \(key) = \(value)") }
func tags(_ c: ModelContext, _ d: FetchDescriptor<Item>) -> String {
	do { return try c.fetch(d).map { $0.tag }.joined(separator: ",") } catch { return label(error) }
}
func sorted(_ c: ModelContext, _ s: [SortDescriptor<Item>]) -> String { tags(c, FetchDescriptor<Item>(sortBy: s)) }
func matching(_ c: ModelContext, _ p: Predicate<Item>) -> String {
	tags(c, FetchDescriptor<Item>(predicate: p, sortBy: [SortDescriptor(\Item.tag, comparator: .lexical)]))
}
func count(_ c: ModelContext, _ d: FetchDescriptor<Item>) -> String {
	do { return String(try c.fetchCount(d)) } catch { return label(error) }
}
func ids(_ c: ModelContext, _ d: FetchDescriptor<Item>) -> String {
	do { return try c.fetchIdentifiers(d).map { id in (c.model(for: id) as? Item)?.tag ?? "?" }.joined(separator: ",") } catch { return label(error) }
}

func run() throws {
	let c = try open()
	switch args[1] {
	case "nil":
		for (t, s, n) in [("s2", 2, "b"), ("nil1", nil, nil), ("s1", 1, "a"), ("nil2", nil, nil), ("s3", 3, "c")] as [(String, Int?, String?)] {
			c.insert(Item(t, nick: n, score: s)); try c.save()
		}
		say("intForward", sorted(c, [SortDescriptor(\Item.score)]))
		say("intReverse", sorted(c, [SortDescriptor(\Item.score, order: .reverse)]))
		say("stringForward", sorted(c, [SortDescriptor(\Item.nick)]))
		say("stringReverse", sorted(c, [SortDescriptor(\Item.nick, order: .reverse)]))
	case "strings":
		for n in ["b", "a10", "A", "é", "a2", "Z", "a", "e", "B", "f", "_x", "1", "E", " a"] {
			c.insert(Item("[\(n)]", name: n)); try c.save()
		}
		say("default", sorted(c, [SortDescriptor(\Item.name)]))
		say("defaultReverse", sorted(c, [SortDescriptor(\Item.name, order: .reverse)]))
		say("lexical", sorted(c, [SortDescriptor(\Item.name, comparator: .lexical)]))
		say("localized", sorted(c, [SortDescriptor(\Item.name, comparator: .localized)]))
		say("localizedStandard", sorted(c, [SortDescriptor(\Item.name, comparator: .localizedStandard)]))
	case "ties":
		for t in ["d", "b", "e"] { c.insert(Item(t, rank: 1)); try c.save() }
		c.insert(Item("c", rank: 0)); c.insert(Item("a", rank: 1)); try c.save()
		for t in ["j", "g", "i", "f", "h"] { c.insert(Item(t, rank: 1)) }
		try c.save()
		say("noSort", tags(c, FetchDescriptor<Item>()))
		say("noSortAgain", tags(c, FetchDescriptor<Item>()))
		say("byRank", sorted(c, [SortDescriptor(\Item.rank)]))
		say("byRankReverse", sorted(c, [SortDescriptor(\Item.rank, order: .reverse)]))
		let all = try c.fetch(FetchDescriptor<Item>())
		all.first { $0.tag == "b" }!.name = "edited"; try c.save()
		say("noSortAfterEdit", tags(c, FetchDescriptor<Item>()))
		say("byRankAfterEdit", sorted(c, [SortDescriptor(\Item.rank)]))
		c.delete(all.first { $0.tag == "e" }!); try c.save()
		c.insert(Item("k", rank: 1)); try c.save()
		say("noSortAfterDeleteInsert", tags(c, FetchDescriptor<Item>()))
		c.insert(Item("u1", rank: 1)); c.insert(Item("u2", rank: 0)); c.insert(Item("u3", rank: 1))
		say("noSortPending", tags(c, FetchDescriptor<Item>()))
		say("byRankPending", sorted(c, [SortDescriptor(\Item.rank)]))
	case "toone":
		let zed = Owner("zed"), amy = Owner("amy")
		for (t, o) in [("toZed", zed), ("none1", nil), ("toAmy", amy), ("none2", nil)] as [(String, Owner?)] {
			let item = Item(t); c.insert(item); item.owner = o; try c.save()
		}
		say("forward", sorted(c, [SortDescriptor(\Item.owner?.name)]))
		say("reverse", sorted(c, [SortDescriptor(\Item.owner?.name, order: .reverse)]))
		say("thenByTag", sorted(c, [SortDescriptor(\Item.owner?.name), SortDescriptor(\Item.tag)]))
	case "window":
		for t in ["a", "b", "c", "d"] { c.insert(Item(t)); try c.save() }
		var d = FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.tag)])
		// One call per process: some of them end the process.
		let spec = args[3].split(separator: ":").map { Int($0) }
		d.fetchLimit = spec[0]; d.fetchOffset = spec[1]
		switch args[4] {
		case "fetch": say("\(args[3]).fetch", "[\(tags(c, d))]")
		case "count": say("\(args[3]).count", count(c, d))
		case "ids": d.sortBy = []; say("\(args[3]).ids.unsorted", "\(ids(c, d).split(separator: ",").count)")
		default: d.includePendingChanges = false; say("\(args[3]).ids.committed", "[\(ids(c, d))]")
		}
	case "compare":
		let o = Owner("amy", age: 3), o2 = Owner("bob")
		for (t, n, s, owner) in [("x", "a", 1, o), ("y", "b", 9, o2), ("nil", nil, nil, nil)] as [(String, String?, Int?, Owner?)] {
			let item = Item(t, nick: n, score: s); c.insert(item); item.owner = owner
		}
		try c.save()
		say("eqValue", matching(c, #Predicate { $0.nick == "a" }))
		say("neValue", matching(c, #Predicate { $0.nick != "a" }))
		say("eqNil", matching(c, #Predicate { $0.nick == nil }))
		say("neNil", matching(c, #Predicate { $0.nick != nil }))
		say("notEq", matching(c, #Predicate { !($0.nick == "a") }))
		say("coalesceLess", matching(c, #Predicate { ($0.score ?? 0) < 5 }))
		say("forceLess", matching(c, #Predicate { $0.score! < 5 }))
		say("forceNotLess", matching(c, #Predicate { !($0.score! < 5) }))
		say("flatMapLess", matching(c, #Predicate { item in item.score.flatMap { $0 < 5 } == true }))
		say("flatMapNotTrue", matching(c, #Predicate { item in item.score.flatMap { $0 < 5 } != true }))
		say("ifLetLess", matching(c, #Predicate { item in if let s = item.score { s < 5 } else { false } }))
		say("chainEq", matching(c, #Predicate { $0.owner?.name == "amy" }))
		say("chainNe", matching(c, #Predicate { $0.owner?.name != "amy" }))
		say("chainNil", matching(c, #Predicate { $0.owner?.name == nil }))
		say("ownerNil", matching(c, #Predicate { $0.owner == nil }))
		say("chainAgeNe", matching(c, #Predicate { $0.owner?.age != 3 }))
		say("chainAgeNil", matching(c, #Predicate { $0.owner?.age == nil }))
		say("chainCoalesce", matching(c, #Predicate { ($0.owner?.age ?? 0) < 5 }))
		say("inList", matching(c, #Predicate { item in ["a", "zz"].contains(item.tag) || ["x"].contains(item.tag) }))
		say("nickInList", matching(c, #Predicate { item in item.nick.flatMap { ["a"].contains($0) } != true }))
	case "text":
		let same = ComparisonResult.orderedSame
		for n in ["Apple", "apple", "APPLE", "Äpple", "pineapple", "Cafe\u{301}", "Café", "cafe", "a%b", "a_b"] {
			c.insert(Item("[\(n)]", name: n))
		}
		try c.save()
		say("eq", matching(c, #Predicate { $0.name == "apple" }))
		say("eqComposed", matching(c, #Predicate { $0.name == "Caf\u{e9}" }))
		say("contains", matching(c, #Predicate { $0.name.contains("apple") }))
		say("containsE", matching(c, #Predicate { $0.name.contains("e") }))
		say("containsEmpty", matching(c, #Predicate { $0.name.contains("") }))
		say("containsPercent", matching(c, #Predicate { $0.name.contains("%") }))
		say("lsContains", matching(c, #Predicate { $0.name.localizedStandardContains("apple") }))
		say("lsContainsCafe", matching(c, #Predicate { $0.name.localizedStandardContains("cafe") }))
		say("lsContainsEmpty", matching(c, #Predicate { $0.name.localizedStandardContains("") }))
		say("starts", matching(c, #Predicate { $0.name.starts(with: "App") }))
		say("less", matching(c, #Predicate { $0.name < "apple" }))
		say("ciCompare", matching(c, #Predicate { $0.name.caseInsensitiveCompare("apple") == same }))
		say("lsCompare", matching(c, #Predicate { $0.name.localizedCompare("apple") == same }))
	case "many":
		let both = Owner("both"), one = Owner("one"), empty = Owner("empty")
		for o in [both, one, empty] { c.insert(o) }
		for (t, o, r) in [("p", both, 1), ("q", both, 2), ("r", one, 2)] { let item = Item(t, rank: r); c.insert(item); item.owner = o }
		c.insert(Item("s")); try c.save()
		func owners(_ p: Predicate<Owner>) -> String {
			do { return try c.fetch(FetchDescriptor<Owner>(predicate: p, sortBy: [SortDescriptor(\Owner.name)])).map { $0.name }.joined(separator: ",") } catch { return label(error) }
		}
		say("containsWhere", owners(#Predicate { o in o.items.contains { $0.rank == 1 } }))
		say("notContainsWhere", owners(#Predicate { o in !o.items.contains { $0.rank == 1 } }))
		say("allSatisfy", owners(#Predicate { o in o.items.allSatisfy { $0.rank == 2 } }))
		say("isEmpty", owners(#Predicate { $0.items.isEmpty }))
		say("notEmpty", owners(#Predicate { !$0.items.isEmpty }))
		say("count2", owners(#Predicate { $0.items.count == 2 }))
		say("filterCount", owners(#Predicate { o in o.items.filter { $0.rank == 2 }.count == 1 }))
		say("toOne", matching(c, #Predicate { $0.owner?.name == "both" }))
		say("throughOwnerItems", matching(c, #Predicate { item in item.owner.flatMap { $0.items.count == 2 } == true }))
	case "pending":
		for (t, r) in [("a", 1), ("b", 2), ("c", 1), ("d", 1)] { c.insert(Item(t, rank: r)) }
		try c.save()
		let all = try c.fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.tag)]))
		all[0].rank = 2            // a leaves rank 1
		all[1].rank = 1            // b joins rank 1
		all[2].tag = "z"           // c moves in the sort
		c.delete(all[3])           // d deleted
		c.insert(Item("e", rank: 1))
		for include in [true, false] {
			var d = FetchDescriptor<Item>(predicate: #Predicate { $0.rank == 1 }, sortBy: [SortDescriptor(\Item.tag)])
			d.includePendingChanges = include
			say("include=\(include)", "[\(tags(c, d))] count=\(count(c, d)) ids=\(ids(c, d).split(separator: ",").count) [\(ids(c, d))]")
			var u = FetchDescriptor<Item>(predicate: #Predicate { $0.rank == 1 }); u.includePendingChanges = include
			say("noSort.include=\(include)", "[\(tags(c, u))] ids=[\(ids(c, u))]")
			d.fetchLimit = 2; d.fetchOffset = 1
			say("window.include=\(include)", "[\(tags(c, d))] count=\(count(c, d)) ids=[\(ids(c, d))]")
		}
		var batched = FetchDescriptor<Item>()
		do { _ = try c.fetch(batched, batchSize: 2); say("batchPendingInclude", "ok") } catch { say("batchPendingInclude", label(error)) }
		do { _ = try c.fetchIdentifiers(FetchDescriptor<Item>(sortBy: [SortDescriptor(\Item.tag)]), batchSize: 2); say("batchIdsSort", "ok") } catch { say("batchIdsSort", label(error)) }
		batched.includePendingChanges = false
		do { let r = try c.fetch(batched, batchSize: 2); say("batchNoInclude", "ok \(r.count)") } catch { say("batchNoInclude", label(error)) }
	case "reject":
		c.insert(Item("a", name: "n")); try c.save()
		let saved = try c.fetch(FetchDescriptor<Item>())[0].persistentModelID
		let which = args[3]
		let out: String
		switch which {
		case "predID": out = matching(c, #Predicate { $0.persistentModelID == saved })
		case "predIDIn": let list = [saved]; out = matching(c, #Predicate { list.contains($0.persistentModelID) })
		case "predTransient": out = matching(c, #Predicate { $0.temp == 0 })
		case "predComputed": out = matching(c, #Predicate { $0.upper == "N" })
		case "predCount": out = matching(c, #Predicate { $0.name.count == 1 })
		case "sortID": out = sorted(c, [SortDescriptor(\Item.persistentModelID)])
		case "sortTransient": out = sorted(c, [SortDescriptor(\Item.temp)])
		case "sortComputed": out = sorted(c, [SortDescriptor(\Item.upper)])
		case "sortNameCount": out = sorted(c, [SortDescriptor(\Item.name.count)])
		default: out = "unknown case"
		}
		say(which, out)
	case "unwrap":
		for (t, s) in [("low", 1), ("high", 9)] { c.insert(Item(t, score: s)) }
		try c.save()
		say("forceLessNoNil", matching(c, #Predicate { $0.score! < 5 }))
	case "required", "cross":
		try refs(args[1], args[3])
	case "spy":
		try spy()
	default:
		say("unknown", "section")
	}
}


// Rows whose required to-one leads nowhere in their own store: one case per process, any step may end it.
func refs(_ kind: String, _ step: String) throws {
	func container() throws -> ModelContainer {
		let config = onDisk
			? ModelConfiguration(url: URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".store"))
			: ModelConfiguration(isStoredInMemoryOnly: true)
		return try ModelContainer(for: Holder.self, Mate.self, configurations: config)
	}
	func context(_ of: ModelContainer) -> ModelContext { let c = ModelContext(of); c.autosaveEnabled = false; return c }
	func save(_ c: ModelContext, _ key: String) {
		do { try c.save(); say(key, "saved") } catch { say(key, label(error)) }
	}
	let main = try container()
	let writer = context(main)
	if kind == "required" {
		let mate = Mate("m")
		writer.insert(Holder("h", mate: mate))
		save(writer, "\(step).first")
		writer.delete(mate)
		save(writer, "\(step).afterDelete")
	} else {
		let other = context(try container())
		let mate = Mate("m")
		other.insert(mate)
		save(other, "\(step).other")
		writer.insert(Holder("h", mate: mate))
		save(writer, "\(step).cross")
	}
	let reader = context(main)
	var d = FetchDescriptor<Holder>()
	if step == "predicate" { d.predicate = #Predicate { $0.mate.name == "m" } }
	if step == "sort" { d.sortBy = [SortDescriptor(\Holder.mate.name)] }
	do {
		let found = try reader.fetch(d)
		say("\(step).fetched", "\(found.count)")
		if step == "read" { for h in found { say("read.mateName", h.mate.name == "m" ? "stored" : "different") } }
	} catch { say("\(step).fetched", label(error)) }
}
