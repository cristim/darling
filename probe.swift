import Foundation
import SwiftData
@Model final class Owner { @Attribute(.unique) var key: Int; var v: Int; var best: Dot?; @Relationship(deleteRule: .nullify, inverse: \Dot.to) var dots: [Dot] = []; init(_ k: Int, _ v: Int = 0) { key = k; self.v = v } }
@Model final class Dot { var key: Int; var v: Int = 0; var to: Owner?; init(_ k: Int) { key = k } }
@Model final class Watch { var key: Int; @Relationship(deleteRule: .nullify, inverse: nil) var one: Owner?; init(_ k: Int) { key = k } }
@Model final class Pair { #Unique<Pair>([\.a, \.b]); var a: Int?; var b: Int?; var v: Int; init(_ a: Int?, _ b: Int?, _ v: Int) { self.a = a; self.b = b; self.v = v } }
@Model final class Loose { @Attribute(.unique) var key: Int?; var v: Int; init(_ k: Int?, _ v: Int) { key = k; self.v = v } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Owner.self, Dot.self, Watch.self, Pair.self, Loose.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
func context() -> ModelContext { let x = ModelContext(box); x.autosaveEnabled = false; return x }
let c = context()
func show(_ s: String) throws {
    let n = context()
    print(s, "owners", try n.fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\.key)])).map { "\($0.key) v\($0.v) dots \($0.dots.map(\.key).sorted()) best \($0.best.map { String($0.key) } ?? "nil")" },
        "dots", try n.fetch(FetchDescriptor<Dot>(sortBy: [SortDescriptor(\.key)])).map { "\($0.key) v\($0.v) to \($0.to.map { String($0.key) } ?? "nil")" },
        "watch", try n.fetch(FetchDescriptor<Watch>()).map { "one \($0.one.map { String($0.key) } ?? "nil")" },
        "pairs", try n.fetch(FetchDescriptor<Pair>(sortBy: [SortDescriptor(\.v)])).map(\.v), "loose", try n.fetch(FetchDescriptor<Loose>(sortBy: [SortDescriptor(\.v)])).map(\.v))
}
func save(_ x: ModelContext) { do { try x.save(); print("saved") } catch { print("threw", type(of: error)) } }
switch CommandLine.arguments[1] {
case "1": c.insert(Pair(5, nil, 1)); save(c); c.insert(Pair(5, nil, 2)); save(c); try show("compound nil, two saves")
case "2": c.insert(Pair(nil, nil, 1)); c.insert(Pair(nil, nil, 2)); save(c); try show("compound all nil, one save")
case "3": c.insert(Loose(nil, 1)); c.insert(Loose(nil, 2)); save(c); try show("single nil, one save")
case "4", "5": // the updated row loses its place: who gets its members, its to-one and the references to it
    let o = Owner(1, 1), p = Owner(2, 2), d = Dot(1), e = Dot(2), f = Dot(3)
    c.insert(o); c.insert(p); c.insert(d); c.insert(e); c.insert(f); 
    d.to = p; e.to = o; p.best = f; save(c); try show("seed")
    if CommandLine.arguments[1] == "4" { p.key = 1; p.v = 9; save(c) } else { let x = context(); let q = try x.fetch(FetchDescriptor<Owner>(predicate: #Predicate { $0.key == 2 }))[0]; q.key = 1; save(x) }
    try show("dropped")
case "6", "7": // a stale context changes a row that refers to a row deleted since
    let o = Owner(1), w = Watch(1), d = Dot(1); c.insert(o); c.insert(w); c.insert(d); if CommandLine.arguments[1] == "7" { w.one = o }; d.to = o; save(c)
    let s = context(); let sw = try s.fetch(FetchDescriptor<Watch>())[0], sd = try s.fetch(FetchDescriptor<Dot>())[0]; _ = sw.one?.key; _ = sd.to?.key
    let k = context(); k.delete(try k.fetch(FetchDescriptor<Owner>())[0]); save(k); if CommandLine.arguments[1] == "6" { try show("deleted") }
    if CommandLine.arguments[1] == "6" { sd.v = 7 } else { sw.key = 7 }
    save(s); try show("stale save")
case "8": // update of a row deleted since
    let d = Dot(1); c.insert(d); save(c)
    let s = context(); let sd = try s.fetch(FetchDescriptor<Dot>())[0]; _ = sd.v
    let k = context(); k.delete(try k.fetch(FetchDescriptor<Dot>())[0]); save(k); sd.v = 5; save(s); try show("update of a deleted row")
default: // an upsert whose old members belong to the stored row, and a member moved from another owner
    let o = Owner(1), p = Owner(2), d = Dot(1), e = Dot(2); c.insert(o); c.insert(p); c.insert(d); c.insert(e); d.to = o; e.to = p; save(c)
    let n = Owner(1, 5); c.insert(n); e.to = n; save(c); try show("upsert taking a member")
}
