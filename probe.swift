import Foundation
import SwiftData
@Model final class Owner { @Attribute(.unique) var key: Int; @Relationship(deleteRule: .cascade, inverse: \Dot.to) var dots: [Dot] = []; init(_ k: Int) { key = k } }
@Model final class Dot { @Attribute(.unique) var key: Int; var v: Int; var to: Owner?; init(_ k: Int, _ v: Int) { key = k; self.v = v } }
@Model final class Pair { #Unique<Pair>([\.a, \.b]); var a: Int?; var b: Int?; var v: Int; init(_ a: Int?, _ b: Int?, _ v: Int) { self.a = a; self.b = b; self.v = v } }
@Model final class Two { @Attribute(.unique) var k: Int; @Attribute(.unique) var p: Int; var v: Int; init(_ k: Int, _ p: Int, _ v: Int) { self.k = k; self.p = p; self.v = v } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Owner.self, Dot.self, Pair.self, Two.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
let c = ModelContext(box); c.autosaveEnabled = false
func show(_ s: String) throws {
    let n = ModelContext(box)
    print(s, "owners", try n.fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\.key)])).map { "\($0.key):\($0.dots.map(\.key).sorted())" },
        "dots", try n.fetch(FetchDescriptor<Dot>(sortBy: [SortDescriptor(\.key)])).map { "\($0.key) v\($0.v) to \($0.to.map { String($0.key) } ?? "nil")" },
        "pairs", try n.fetch(FetchDescriptor<Pair>(sortBy: [SortDescriptor(\.v)])).map { "\($0.a ?? -1),\($0.b ?? -1) v\($0.v)" },
        "twos", try n.fetch(FetchDescriptor<Two>(sortBy: [SortDescriptor(\.v)])).map { "\($0.k),\($0.p) v\($0.v)" })
}
func save(_ x: ModelContext) { do { try x.save(); print("saved") } catch { print("threw", type(of: error)) } }
switch CommandLine.arguments[1] {
case "1": // upsert replaces a to-one that has an inverse
    let o1 = Owner(1), o2 = Owner(2), d = Dot(1, 1); c.insert(o1); c.insert(o2); c.insert(d); d.to = o1; save(c); try show("seed")
    c.insert(Dot(1, 2)); save(c); try show("nil")
    let e = Dot(1, 3); c.insert(e); e.to = o2; save(c); try show("other")
case "2": // composite
    c.insert(Pair(1, 1, 1)); c.insert(Pair(1, 2, 2)); save(c); c.insert(Pair(1, 1, 3)); save(c); try show("upsert")
    c.insert(Pair(5, nil, 4)); c.insert(Pair(5, nil, 5)); save(c); try show("nil member")
    let x = Pair(9, 9, 6); c.insert(x); save(c); x.a = 1; x.b = 2; save(c); try show("update to a taken pair")
case "3": // one insert matching two rows
    c.insert(Two(1, 1, 1)); c.insert(Two(2, 2, 2)); save(c); c.insert(Two(1, 2, 3)); save(c); try show("two matches")
case "4", "5": // Y moves to a value of X while X is dropped for moving onto Z
    let z = Two(9, 9, 9), a = Two(1, 1, 1), b = Two(2, 2, 2); c.insert(z); save(c); c.insert(a); save(c); c.insert(b); save(c)
    let (y, x) = CommandLine.arguments[1] == "4" ? (a, b) : (b, a)
    y.p = x.p; x.k = 9; save(c); try show("chain")
case "6": // a stale context saves a row that refers to a deleted one
    let o = Owner(1), d = Dot(1, 1); c.insert(o); c.insert(d); d.to = o; save(c)
    let s = ModelContext(box); s.autosaveEnabled = false
    let sd = try s.fetch(FetchDescriptor<Dot>())[0]; _ = sd.to?.key
    d.to = nil; save(c); c.delete(o); save(c); sd.v = 7; save(s); try show("stale")
case "7": // two inserts became one row, then both objects change
    let a = Dot(1, 1), b = Dot(1, 2); c.insert(a); c.insert(b); save(c); try show("merged")
    print("one identifier", a.persistentModelID == b.persistentModelID); a.v = 10; save(c); try show("first changed"); b.v = 20; save(c); try show("second changed")
default: // a dropped owner with cascade children
    let o = Owner(1), p = Owner(2), d = Dot(1, 1); c.insert(o); c.insert(p); c.insert(d); d.to = p; save(c); p.key = 1; save(c); try show("dropped owner")
}
