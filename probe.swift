import Foundation
import SwiftData
@Model final class Dot { var n: Int; var to: Owner?; init(_ n: Int) { self.n = n } }
@Model final class Owner { @Attribute(.unique) var key: Int; var note: Int?; var best: Dot?
    @Relationship(deleteRule: .nullify, inverse: \Dot.to) var dots: [Dot] = []
    init(_ key: Int, _ note: Int? = nil) { self.key = key; self.note = note } }
@Model final class Two { @Attribute(.unique) var k: Int; @Attribute(.unique) var p: Int; var v: Int; init(_ k: Int, _ p: Int, _ v: Int) { self.k = k; self.p = p; self.v = v } }
@Model final class Pass { var n: Int; var holder: Person?; init(_ n: Int) { self.n = n } }
@Model final class Person { @Attribute(.unique) var key: Int
    @Relationship(inverse: \Pass.holder) var pass: Pass?
    init(_ key: Int) { self.key = key } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Owner.self, Dot.self, Two.self, Pass.self, Person.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
func context() -> ModelContext { let x = ModelContext(box); x.autosaveEnabled = false; return x }
let c = context()
func text(_ v: Int?) -> String { v.map(String.init) ?? "nil" }
func save(_ x: ModelContext) { do { try x.save(); print("saved") } catch { print("threw", type(of: error)) } }
func owners() throws {
    print(" owners", try context().fetch(FetchDescriptor<Owner>(sortBy: [SortDescriptor(\.key)])).map { "k\($0.key) note \(text($0.note)) best \(text($0.best?.n)) dots \($0.dots.map(\.n).sorted())" })
}
func twos() throws { print(" twos", try context().fetch(FetchDescriptor<Two>(sortBy: [SortDescriptor(\.v)])).map { "k\($0.k) p\($0.p) v\($0.v)" }) }
func people() throws {
    print(" people", try context().fetch(FetchDescriptor<Person>(sortBy: [SortDescriptor(\.key)])).map { "k\($0.key) pass \(text($0.pass?.n))" },
          "passes", try context().fetch(FetchDescriptor<Pass>(sortBy: [SortDescriptor(\.n)])).map { "\($0.n) holder \(text($0.holder?.key))" })
}
let which = CommandLine.arguments[1]
switch which {
case "m1", "m2", "m3", "m4", "m8":
    let h = Owner(1, 10), d = Owner(2, 20), f1 = Dot(1), f2 = Dot(2), f3 = Dot(3), d1 = Dot(4), d2 = Dot(5)
    for x in [f1, f2, f3, d1, d2] { c.insert(x) }
    c.insert(h); c.insert(d); h.best = f1; d.best = f2; h.dots = [d2]; d.dots = [d1]; save(c)
    if which == "m2" { d.best = f3 }
    if which == "m3" { d.best = nil }
    if which == "m4" { d.note = nil }
    if which == "m8" { d.dots = [] }
    d.key = 1; save(c); try owners()
case "m5", "m6":
    let a = Owner(1, 10), b = Owner(2, 20); c.insert(a); save(c); c.insert(b); save(c)
    if which == "m5" { a.key = 7; b.key = 7 } else { b.key = 7; a.key = 7 }
    save(c); try owners()
case "t1": // an update matching two rows
    c.insert(Two(1, 1, 1)); c.insert(Two(2, 2, 2)); save(c); let d = Two(3, 3, 3); c.insert(d); save(c); d.k = 1; d.p = 2; save(c); try twos()
case "t2": // two rows each moving onto a value the other keeps
    let a = Two(1, 1, 1), b = Two(2, 2, 2); c.insert(a); c.insert(b); save(c); a.k = 2; b.p = 1; save(c); try twos()
case "t3": // a merge that hands the holder a value a third row keeps
    let h = Two(1, 1, 1), r = Two(2, 2, 2), d = Two(3, 3, 3); c.insert(h); c.insert(r); c.insert(d); save(c); d.k = 1; d.p = 2; d.v = 4; save(c); try twos()
case "o1": // one-to-one: upsert replaces a to-one
    let a = Person(1), p1 = Pass(1); c.insert(a); c.insert(p1); a.pass = p1; save(c); try people()
    let n = Person(1), p2 = Pass(2); c.insert(n); c.insert(p2); n.pass = p2; save(c); try people()
case "o2": // one-to-one: the new target already has a partner
    let a = Person(1), b = Person(2), p1 = Pass(1), p2 = Pass(2); c.insert(a); c.insert(b); c.insert(p1); c.insert(p2); a.pass = p1; b.pass = p2; save(c); try people()
    let n = Person(1); c.insert(n); n.pass = p2; save(c); try people()
case "o3": // one-to-one: an updated duplicate hands over its to-one
    let a = Person(1), b = Person(2), p1 = Pass(1), p2 = Pass(2); c.insert(a); c.insert(b); c.insert(p1); c.insert(p2); a.pass = p1; b.pass = p2; save(c)
    b.key = 1; save(c); try people()
case "u1": // update of a row deleted since, from another context
    let d = Owner(1); c.insert(d); save(c)
    let s = context(); let sd = try s.fetch(FetchDescriptor<Owner>())[0]; _ = sd.key
    let k = context(); k.delete(try k.fetch(FetchDescriptor<Owner>())[0]); save(k); sd.note = 5; save(s); try owners()
case "m9", "m10": // the updated row's to-one and note were never set
    let h = Owner(1, 10), f1 = Dot(1); c.insert(f1); c.insert(h); h.best = f1; save(c)
    let d = Owner(2); c.insert(d); save(c)
    if which == "m10" { d.note = 99 }
    d.key = 1; save(c); try owners()
case "m11": // two rows moving to one new value, the later one also changing its note
    let a = Owner(1, 10), b = Owner(2, 20); c.insert(a); save(c); c.insert(b); save(c); a.key = 7; b.key = 7; b.note = 99; save(c); try owners()
case "t1r": // the two matches the other way round
    c.insert(Two(1, 1, 1)); save(c); c.insert(Two(2, 2, 2)); save(c); let d = Two(3, 3, 3); c.insert(d); save(c); d.k = 2; d.p = 1; save(c); try twos()
case "t2r": // each onto the other's value, inserted in the other order
    let b = Two(2, 2, 2); c.insert(b); save(c); let a = Two(1, 1, 1); c.insert(a); save(c); a.k = 2; b.p = 1; save(c); try twos()
case "t2s":
    let a = Two(1, 1, 1); c.insert(a); save(c); let b = Two(2, 2, 2); c.insert(b); save(c); a.k = 2; b.p = 1; save(c); try twos()
default: break
}
