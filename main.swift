import Foundation
import SwiftData

@Model final class Tag { var n: Int; var owner: Item?; init(_ n: Int) { self.n = n } }
@Model final class Item {
    @Attribute(.unique) var key: Int
    var note: Int?
    var count: Int
    @Relationship(deleteRule: .nullify, inverse: \Tag.owner) var tags: [Tag]
    init(key: Int, note: Int?, count: Int) { self.key = key; self.note = note; self.count = count; self.tags = [] }
}
@Model final class Loose { @Attribute(.unique) var key: Int?; var v: Int; init(_ k: Int?, _ v: Int) { key = k; self.v = v } }

func show(_ what: String, _ c: ModelContext) throws {
    let items = try c.fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\.key)]))
    let tags = try c.fetch(FetchDescriptor<Tag>(sortBy: [SortDescriptor(\.n)]))
    print(what, "items", items.map { "key \($0.key) note \($0.note.map(String.init) ?? "nil") count \($0.count) tags \($0.tags.map(\.n).sorted())" },
          "tags", tags.map { "\($0.n) owner \($0.owner.map { String($0.key) } ?? "nil")" })
}
func fresh() throws -> ModelContainer {
    try ModelContainer(for: Item.self, Tag.self, Loose.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
}
func seeded() throws -> (ModelContainer, PersistentIdentifier) {
    let box = try fresh(); let c = ModelContext(box)
    let a = Item(key: 1, note: 5, count: 1); c.insert(a); a.tags = [Tag(1), Tag(2)]
    try c.save(); try show("  seed", c)
    return (box, a.persistentModelID)
}
print("== same key, no tags, note nil")
do {
    let (box, old) = try seeded(); let c = ModelContext(box)
    let b = Item(key: 1, note: nil, count: 2); c.insert(b); try c.save()
    try show("  same context", c); try show("  new context", ModelContext(box))
    print("  identifier kept", b.persistentModelID == old)
}
print("== same key, one other tag")
do {
    let (box, _) = try seeded(); let c = ModelContext(box)
    let b = Item(key: 1, note: 7, count: 3); c.insert(b); b.tags = [Tag(3)]; try c.save()
    try show("  new context", ModelContext(box))
}
print("== two inserts with one key in one save")
do {
    let box = try fresh(); let c = ModelContext(box)
    c.insert(Item(key: 4, note: 1, count: 1)); c.insert(Item(key: 4, note: 2, count: 2))
    do { try c.save(); print("  saved") } catch { print("  save threw", type(of: error)) }
    let n = ModelContext(box); print("  rows", try n.fetchCount(FetchDescriptor<Item>()))
}
print("== update that makes a duplicate")
do {
    let box = try fresh(); let c = ModelContext(box)
    let a = Item(key: 1, note: nil, count: 1), b = Item(key: 2, note: nil, count: 2); c.insert(a); c.insert(b); try c.save()
    b.key = 1
    do { try c.save(); print("  saved") } catch { print("  save threw", type(of: error)) }
    try show("  new context", ModelContext(box))
}
print("== nil unique values")
do {
    let box = try fresh(); let c = ModelContext(box)
    c.insert(Loose(nil, 1)); try c.save(); c.insert(Loose(nil, 2)); try c.save()
    print("  rows", try ModelContext(box).fetchCount(FetchDescriptor<Loose>()))
}
