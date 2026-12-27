import Foundation
import SwiftData
@Model final class Dot { var n: Int; init(_ n: Int) { self.n = n } }
@Model final class Owner { @Attribute(.unique) var key: Int; var tag: Int; var note: Int?; var best: Dot?
    init(_ key: Int, _ note: Int?) { self.key = key; self.tag = key; self.note = note } }
setvbuf(stdout, nil, _IONBF, 0)
let box = try ModelContainer(for: Owner.self, Dot.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
func context() -> ModelContext { let x = ModelContext(box); x.autosaveEnabled = false; return x }
let c = context()
func text(_ v: Int?) -> String { v.map(String.init) ?? "nil" }
let which = CommandLine.arguments[1]
let dots = (1...4).map { Dot($0) }; dots.forEach { c.insert($0) }
let low = Owner(1, 10), high = Owner(2, 20)
c.insert(low); try c.save(); low.best = dots[0]; c.insert(high); try c.save(); high.best = dots[1]; try c.save()
let holderHigh = which.hasSuffix("high")
let h = holderHigh ? high : low, m = holderHigh ? low : high
if which.hasPrefix("both") { h.note = 11; h.best = dots[2]; m.note = 99; m.best = dots[3]; m.key = h.key }
else if which.hasPrefix("holder-nil") { h.note = nil; h.best = nil; m.key = h.key }
else if which.hasPrefix("holder") { h.note = 11; h.best = dots[2]; m.key = h.key }
else if which.hasPrefix("new") { h.note = 11; h.best = dots[2]; m.note = 99; m.best = dots[3]; h.key = 7; m.key = 7 }
try c.save()
print("RESULT", which, try context().fetch(FetchDescriptor<Owner>()).map { "tag \($0.tag) key \($0.key) note \(text($0.note)) best \(text($0.best?.n))" })
