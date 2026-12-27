import Foundation
import SwiftData
@Model final class Dot { var n: Int; init(_ n: Int) { self.n = n } }
@Model final class Owner { @Attribute(.unique) var key: Int; var tag: Int; var note: Int?; var word: Int; var best: Dot?
    init(_ key: Int, _ note: Int?, word: Int = 0) { self.key = key; self.tag = key; self.note = note; self.word = word } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Owner.self, Dot.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
func context() -> ModelContext { let x = ModelContext(box); x.autosaveEnabled = false; return x }
let c = context()
func text(_ v: Int?) -> String { v.map(String.init) ?? "nil" }
let which = CommandLine.arguments[1]
// the holder is tag 1, the row whose key moves is tag 2
let holderNote: Int? = which.hasPrefix("h-nil") ? nil : 10
let movedNote: Int? = which.contains("m-nil") ? nil : 20
let h = Owner(1, holderNote, word: 100), d = Owner(2, movedNote, word: which.contains("zero") ? 0 : 200)
let f1 = Dot(1), f2 = Dot(2)
c.insert(f1); c.insert(f2); c.insert(h)
if which.contains("separate") { try c.save() }
c.insert(d)
if which.contains("hbest") { h.best = f1 }
if which.contains("mbest") { d.best = f2 }
try c.save()
let x = which.contains("fetched") ? context() : c
let moved = which.contains("fetched") ? try x.fetch(FetchDescriptor<Owner>(predicate: #Predicate { $0.key == 2 }))[0] : d
moved.key = 1
try x.save()
print("RESULT", which, try context().fetch(FetchDescriptor<Owner>()).map { "tag \($0.tag) note \(text($0.note)) word \($0.word) best \(text($0.best?.n))" })
