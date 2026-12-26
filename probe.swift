import Foundation
import SwiftData

@Model final class Item {
	#Index<Item>([\.count], [\.name, \.count])
	#Unique<Item>([\.name])
	var name: String
	var count: Int
	init(name: String, count: Int) { self.name = name; self.count = count }
}
func show<P: SchemaProperty>(_ label: String, _ p: P) {
	print("P \(label) name=\"\(p.name)\" originalName=\"\(p.originalName)\" valueType=\(p.valueType) attribute=\(p.isAttribute) relationship=\(p.isRelationship) transient=\(p.isTransient) optional=\(p.isOptional) unique=\(p.isUnique)")
}
func change<P: SchemaProperty>(_ label: String, _ p: P) {
	var q = p
	q.name = "changed"; show("\(label) after name", q)
	q.originalName = "original"; show("\(label) after originalName", q)
	q.valueType = Int.self; show("\(label) after valueType", q)
}
let i1 = Schema.Index<Item>([\Item.count]), i2 = Schema.Index<Item>([\Item.count]), i3 = Schema.Index<Item>([\Item.name, \Item.count])
let u1 = Schema.Unique<Item>([\Item.name]), u2 = Schema.Unique<Item>([\Item.name])
show("index", i1); show("index two paths", i3); show("index rtree", Schema.Index<Item>(.rtree([\Item.count]))); show("index empty", Schema.Index<Item>([[PartialKeyPath<Item>]]().first ?? []))
show("unique", u1); show("unique two groups", Schema.Unique<Item>([\Item.name], [\Item.count]))
change("index", i1); change("unique", u1)
print("P equal after change index \(i1 == i2) unique \(u1 == u2) hash index \(i1.hashValue == i2.hashValue) unique \(u1.hashValue == u2.hashValue)")
print("P description \(i1) | \(u1) | \(i1.debugDescription) | \(u1.debugDescription)")
let encoder = JSONEncoder(); encoder.outputFormatting = .sortedKeys
print("P json index \((try? encoder.encode(i1)).map { String(decoding: $0, as: UTF8.self) } ?? "throws") unique \((try? encoder.encode(u1)).map { String(decoding: $0, as: UTF8.self) } ?? "throws")")
for m in Item.schemaMetadata { print("P metadata \(Mirror(reflecting: m).children.map { "\($0.label ?? "?")=\(type(of: $0.value))" })") }
let e = Schema([Item.self]).entities[0]
print("P entity indices \(e.indices) constraints \(e.uniquenessConstraints) stored \(e.storedProperties.map { $0.name })")
