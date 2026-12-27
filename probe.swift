// Public-API probe of store files. Prints only its own labels, counts, case names and numbers.
import Foundation
import SwiftData

@Model final class Item {
	var name: String
	init(_ name: String) { self.name = name }
}

func say(_ items: Any...) { print("R", CommandLine.arguments.dropFirst().joined(separator: " "), items.map { "\($0)" }.joined(separator: " ")) }
func label(_ e: any Error) -> String {
	if let s = e as? SwiftDataError {
		let known: [(String, SwiftDataError)] = [("modelValidationFailure", .modelValidationFailure), ("unknownSchema", .unknownSchema),
			("loadIssueModelContainer", .loadIssueModelContainer), ("backwardMigration", .backwardMigration),
			("missingModelContext", .missingModelContext)]
		return "SwiftDataError." + (known.first { $0.1 == s }?.0 ?? "unlisted") + "(code \((e as NSError).code))"
	}
	if let s = e as? DataStoreError {
		switch s {
		case .unsupportedFeature: return "DataStoreError.unsupportedFeature"
		case .invalidPredicate: return "DataStoreError.invalidPredicate"
		default: return "DataStoreError.other"
		}
	}
	return "other(code \((e as NSError).code))"
}
func temporary() -> URL {
	let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString)
	try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
	return url
}
let manager = FileManager.default
func there(_ url: URL) -> String {
	guard manager.fileExists(atPath: url.path) else { return "absent" }
	let size = (try? manager.attributesOfItem(atPath: url.path)[.size] as? Int) ?? -1
	return size == 0 ? "empty" : "nonempty"
}
func open(_ url: URL, allowsSave: Bool = true) throws -> ModelContext {
	let configuration = ModelConfiguration(url: url, allowsSave: allowsSave)
	let container = try ModelContainer(for: Item.self, configurations: configuration)
	let context = ModelContext(container)
	context.autosaveEnabled = false
	return context
}
func count(_ c: ModelContext) -> String { do { return "\(try c.fetchCount(FetchDescriptor<Item>()))" } catch { return label(error) } }
func save(_ c: ModelContext, _ name: String, _ tag: String) {
	c.insert(Item(name))
	do { try c.save(); say(tag, "save returned") } catch { say(tag, "save threw", label(error)) }
}
func opened(_ url: URL, _ tag: String, allowsSave: Bool = true) -> ModelContext? {
	do { let c = try open(url, allowsSave: allowsSave); say(tag, "open returned", "file", there(url), "rows", count(c)); return c }
	catch { say(tag, "open threw", label(error), "file", there(url)); return nil }
}
func seed(_ url: URL) { autoreleasepool { let c = try! open(url); c.insert(Item("seed")); try! c.save() } }
func mode(_ url: URL, _ value: Int) { try! manager.setAttributes([.posixPermissions: value], ofItemAtPath: url.path) }

func run() throws {
	let dir = temporary(), url = dir.appendingPathComponent("s.store")
	defer { mode(dir, 0o755); try? manager.removeItem(at: dir) }
	switch CommandLine.arguments[1] {
	case "missingParent", "missingParentNoSave":
		let deep = dir.appendingPathComponent("a/b/s.store")
		let c = opened(deep, "first", allowsSave: CommandLine.arguments[1] == "missingParent")
		say("parent", manager.fileExists(atPath: deep.deletingLastPathComponent().path) ? "made" : "absent")
		if let c { save(c, "x", "first") ; say("file", there(deep)) }
	case "parentIsFile":
		try Data([1]).write(to: dir.appendingPathComponent("a"))
		if let c = opened(dir.appendingPathComponent("a/s.store"), "first") { save(c, "x", "first") }
	case "emptyFile", "junkFile", "shortJunk":
		let bytes: Data = CommandLine.arguments[1] == "emptyFile" ? Data()
			: Data(repeating: 0x41, count: CommandLine.arguments[1] == "shortJunk" ? 7 : 8192)
		try bytes.write(to: url)
		if let c = opened(url, "first") { save(c, "x", "first"); say("rows", count(c)) }
		say("bytes", (try? Data(contentsOf: url)) == bytes ? "unchanged" : "changed", there(url))
	case "readOnlyFile":
		seed(url); mode(url, 0o444)
		if let c = opened(url, "first") { save(c, "x", "first"); say("rows", count(c)) }
	case "readOnlyDirectory":
		seed(url); mode(dir, 0o555)
		if let c = opened(url, "first") { save(c, "x", "first"); say("rows", count(c)) }
	case "readOnlyDirectoryNew":
		mode(dir, 0o555)
		if let c = opened(url, "first") { save(c, "x", "first"); say("rows", count(c), there(url)) }
	case "noSaveMissing":
		if let c = opened(url, "first", allowsSave: false) { say("file", there(url)); save(c, "x", "first"); say("file", there(url), "rows", count(c)) }
	case "noSaveExisting":
		seed(url)
		if let c = opened(url, "first", allowsSave: false) { save(c, "x", "first"); say("rows", count(c)) }
		if let c = opened(url, "second") { say("rows", count(c)) }
	case "appears":
		say("before", there(url))
		let c = try open(url)
		say("after container", there(url), "entries", (try manager.contentsOfDirectory(atPath: dir.path)).count)
		c.insert(Item("x")); say("after insert", there(url))
		try c.save(); say("after save", there(url))
	case "deleted":
		let c = try open(url); save(c, "one", "first")
		try manager.removeItem(at: url)
		say("removed", "rows", count(c))
		save(c, "two", "second"); say("file", there(url), "rows", count(c))
		if let d = opened(url, "reopen") { say("rows", count(d)) }
	case "deletedAll":
		let c = try open(url); save(c, "one", "first")
		for name in try manager.contentsOfDirectory(atPath: dir.path) { try manager.removeItem(at: dir.appendingPathComponent(name)) }
		save(c, "two", "second"); say("file", there(url), "rows", count(c))
		if let d = opened(url, "reopen") { say("rows", count(d)) }
	case "twoContainers":
		let a = try open(url), b = try open(url)
		save(a, "a1", "a"); say("b rows", count(b))
		save(b, "b1", "b"); say("a rows", count(a), "b rows", count(b))
		save(a, "a2", "a"); say("a rows", count(a), "b rows", count(b))
		if let d = opened(url, "third") { say("rows", count(d)) }
	case "reopen":
		func coded(_ id: PersistentIdentifier) -> Data { let e = JSONEncoder(); e.outputFormatting = [.sortedKeys]; return try! e.encode(id) }
		var ids: [PersistentIdentifier] = []
		try autoreleasepool {
			let c = try open(url); let one = Item("one"), two = Item("two")
			c.insert(one); c.insert(two); try c.save()
			ids = [one.persistentModelID, two.persistentModelID]
			let fetched = try ModelContext(c.container).fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\.name)])).map(\.persistentModelID)
			say("same container", "equal", fetched == ids, "coded equal", fetched.map(coded) == ids.map(coded))
		}
		let c = try open(url)
		let found = try c.fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\.name)]))
		let again = found.map(\.persistentModelID)
		say("rows", found.count, "equal", again == ids, "coded equal", again.map(coded) == ids.map(coded))
		let decoded = try JSONDecoder().decode(PersistentIdentifier.self, from: coded(ids[0]))
		say("decoded old finds row", (c.model(for: decoded) as? Item)?.name == "one")
		c.delete(found[1]); try c.save()
		let three = Item("three"); c.insert(three); try c.save()
		say("new id coded equals deleted last", coded(three.persistentModelID) == coded(again[1]))
	default: say("unknown")
	}
}
