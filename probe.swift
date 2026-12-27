import Foundation
import SwiftData
@Model final class Zed { @Attribute(.unique) var z: Int; @Attribute(.unique) var a: Int; var v: Int; init(_ z: Int, _ a: Int, _ v: Int) { self.z = z; self.a = a; self.v = v } }
@Model final class Two { @Attribute(.unique) var k: Int; @Attribute(.unique) var p: Int; var v: Int; init(_ v: Int) { k = v; p = v; self.v = v } }
@Model final class Dot { var n: Int; var to: Club?; init(_ n: Int) { self.n = n } }
@Model final class Club { @Attribute(.unique) var k: Int; @Attribute(.unique) var p: Int; @Relationship(inverse: \Dot.to) var dots: [Dot] = []; init(_ v: Int) { k = v; p = v } }
@Model final class Leaf { @Attribute(.unique) var key: Int; var tree: Tree?; init(_ k: Int) { key = k } }
@Model final class Tree { var n: Int; var leaves: [Leaf] = []; init(_ n: Int) { self.n = n } }
@Model final class Node { @Attribute(.unique) var key: Int; var parent: Node?; @Relationship(inverse: \Node.parent) var children: [Node] = []; init(_ k: Int) { key = k } }
@Model final class Tri { #Unique<Tri>([\.a, \.b]); @Attribute(.unique) var k: Int; var a: Int; var b: Int; var v: Int; init(_ k: Int, _ a: Int, _ b: Int) { self.k = k; self.a = a; self.b = b; v = k } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Zed.self, Two.self, Dot.self, Club.self, Leaf.self, Tree.self, Node.self, Tri.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
func context() -> ModelContext { let x = ModelContext(box); x.autosaveEnabled = false; return x }
let c = context()
func add<T: PersistentModel>(_ m: T) throws -> T { c.insert(m); try c.save(); return m }
switch CommandLine.arguments[1] {
case "A": _ = try add(Zed(1, 1, 1)); _ = try add(Zed(2, 2, 2)); let d = try add(Zed(3, 3, 3)); d.z = 1; d.a = 2; try c.save()
    print("A", try context().fetch(FetchDescriptor<Zed>()).map { "z\($0.z) a\($0.a) v\($0.v)" })
case "B": let h = try add(Two(1)); _ = try add(Two(2)); let d = try add(Two(3)), e = try add(Two(4)); h.p = 2; d.k = 1; d.p = 8; e.p = 2; try c.save()
    print("B", try context().fetch(FetchDescriptor<Two>()).map { "k\($0.k) p\($0.p) v\($0.v)" }.sorted())
case "C": _ = try add(Club(9)); let y = try add(Club(1)), x = try add(Club(2)), d = try add(Dot(1)); d.to = y; try c.save(); y.p = 2; x.k = 9; try c.save()
    print("C clubs", try context().fetch(FetchDescriptor<Club>()).map { "k\($0.k) dots \($0.dots.map(\.n))" }); print("C dot to", try context().fetch(FetchDescriptor<Dot>()).map { $0.to.map { String($0.k) } ?? "nil" })
case "D": let t = try add(Tree(1)), l = try add(Leaf(1)); l.tree = t; try c.save(); print("D inferred", t.leaves.count); _ = try add(Leaf(1))
    print("D", try context().fetch(FetchDescriptor<Tree>()).map { $0.leaves.count })
case "E": let h = try add(Node(1)), d = try add(Node(2)); d.parent = h; try c.save(); d.key = 1; try c.save()
    print("E", try context().fetch(FetchDescriptor<Node>()).map { "k\($0.key) parent \($0.parent.map { String($0.key) } ?? "nil") children \($0.children.map(\.key))" })
default: _ = try add(Tri(1, 1, 1)); let d = try add(Tri(2, 2, 2)); _ = try add(Tri(3, 3, 1)); d.k = 1; d.a = 3; try c.save()
    print("F", try context().fetch(FetchDescriptor<Tri>()).map { "k\($0.k) a\($0.a) b\($0.b) v\($0.v)" }.sorted())
}
