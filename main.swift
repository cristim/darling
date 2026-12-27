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

@Model final class Dot { @Attribute(.unique) var key: Int; var v: Int; var to: Item?; init(_ k: Int, _ v: Int) { key = k; self.v = v } }

func show(_ what: String, _ c: ModelContext) throws {
    let items = try c.fetch(FetchDescriptor<Item>(sortBy: [SortDescriptor(\.key)]))
    let tags = try c.fetch(FetchDescriptor<Tag>(sortBy: [SortDescriptor(\.n)]))
    print(what, "items", items.map { "key \($0.key) note \($0.note.map(String.init) ?? "nil") count \($0.count) tags \($0.tags.map(\.n).sorted())" },
          "tags", tags.map { "\($0.n) owner \($0.owner.map { String($0.key) } ?? "nil")" })
}
func fresh() throws -> ModelContainer {
    try ModelContainer(for: Item.self, Tag.self, Loose.self, Dot.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
}
func seeded() throws -> (ModelContainer, PersistentIdentifier) {
    let box = try fresh(); let c = ModelContext(box)
    let a = Item(key: 1, note: 5, count: 1); c.insert(a); a.tags = [Tag(1), Tag(2)]
    try c.save(); try show("  seed", c)
    return (box, a.persistentModelID)
}

func dots(_ what: String, _ box: ModelContainer) throws {
    let r = try ModelContext(box).fetch(FetchDescriptor<Dot>(sortBy: [SortDescriptor(\.key)]))
    print(what, r.map { "key \($0.key) v \($0.v) to \($0.to.map { String($0.key) } ?? "nil")" })
}
print("== which identity stays after an upsert")
do {
    let (box, old) = try seeded(); let c = ModelContext(box)
    let b = Item(key: 1, note: nil, count: 2); c.insert(b); let temporary = b.persistentModelID; try c.save()
    let row = try ModelContext(box).fetch(FetchDescriptor<Item>())[0].persistentModelID
    print("  row is the stored one", row == old, "row is the new object's", row == b.persistentModelID, "new object's changed on save", temporary != b.persistentModelID)
    print("  new object's context", b.modelContext != nil, "registered under the old", c.registeredModel(for: old) as Item? != nil)
    b.count = 9; try c.save(); try show("  after another change of the new object", ModelContext(box))
}
print("== upsert while the stored object is loaded in the same context")
do {
    let (box, old) = try seeded(); let c = ModelContext(box)
    let a = c.model(for: old) as! Item; _ = a.count
    let b = Item(key: 1, note: 8, count: 2); c.insert(b); try c.save()
    print("  loaded object count", a.count, "note", a.note.map(String.init) ?? "nil", "same identifier", a.persistentModelID == b.persistentModelID)
}
print("== to-one: nil, then another, in an upsert")
do {
    let box = try fresh(); let c = ModelContext(box)
    let i1 = Item(key: 1, note: nil, count: 1), i2 = Item(key: 2, note: nil, count: 2); c.insert(i1); c.insert(i2)
    let d = Dot(1, 1); c.insert(d); d.to = i1; try c.save(); try dots("  seed", box)
    c.insert(Dot(1, 2)); try c.save(); try dots("  nil", box)
    let e = Dot(1, 3); c.insert(e); e.to = i2; try c.save(); try dots("  other", box)
}
for order in [[1, 2], [2, 1]] {
    print("== inserts in one save, values in order", order)
    for _ in 0..<4 {
        let box = try fresh(); let c = ModelContext(box)
        for v in order { c.insert(Dot(1, v)) }
        try c.save(); try dots("  ", box)
    }
}
print("== update that makes a duplicate")
for first in [true, false] {
    for _ in 0..<3 {
        let box = try fresh(); let c = ModelContext(box)
        let a = Dot(1, 1), b = Dot(2, 2); c.insert(a); try c.save(); c.insert(b); try c.save()
        if first { b.key = 1 } else { a.key = 2 }
        try c.save(); try dots(first ? "  second takes the key of the first" : "  first takes the key of the second", box)
    }
}
print("== swap of two keys in one save")
do {
    let box = try fresh(); let c = ModelContext(box)
    let a = Dot(1, 1), b = Dot(2, 2); c.insert(a); c.insert(b); try c.save()
    a.key = 2; b.key = 1
    do { try c.save(); try dots("  saved", box) } catch { print("  threw", type(of: error)) }
}
print("== the row with the key is deleted in the same save")
do {
    let box = try fresh(); let c = ModelContext(box)
    let a = Dot(1, 1); c.insert(a); try c.save(); c.delete(a); c.insert(Dot(1, 5))
    do { try c.save(); try dots("  saved", box) } catch { print("  threw", type(of: error)) }
}
