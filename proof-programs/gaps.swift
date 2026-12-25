import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
func p(_ l: String, _ v: Any?) { print("VAL", l, "=>", v.map { "\($0)" } ?? "nil") }
var f = DataFrame(); f.append(column: Column(name: "k", contents: ["a","b","a","b","c"])); f.append(column: Column(name: "n", contents: [5,4,3,2,1]))
let n = ColumnID("n", Int.self), k = ColumnID("k", String.self)
let g = f.filter(on: n) { [4,2,1].contains($0 ?? 0) }
p("slice", g); p("csv", String(decoding: try g.csvRepresentation(), as: UTF8.self).debugDescription)
let jo = JSONWritingOptions(); var so = jo; so.sortKeys = true; p("json", String(decoding: try g.jsonRepresentation(options: so), as: UTF8.self))
let e = g["n"]; p("erased indices", Array(e.indices)); p("erased start/end/count", (e.startIndex, e.endIndex, e.count)); p("erased after 1", e.index(after: 1)); p("erased before end", e.index(before: e.endIndex)); p("erased offset 1", e.index(e.startIndex, offsetBy: 1)); p("erased distance", e.distance(from: e.startIndex, to: e.endIndex))
let t = g[n]; p("typed offset 2", t.index(t.startIndex, offsetBy: 2)); p("typed distance", t.distance(from: t.startIndex, to: t.endIndex)); p("typed map", t.map { $0 ?? -1 }); p("typed first/last", (t.first ?? nil, t.last ?? nil)); p("typed sum", t.sum()); p("typed prefix", Array(t.prefix(2).indices)); p("typed filter", Array(t.filter { ($0 ?? 0) < 3 }.indices))
p("rows reversed", g.rows.reversed().map(\.index)); p("rows distance", g.rows.distance(from: g.rows.startIndex, to: g.rows.endIndex)); p("rows offset 1", g.rows.index(g.rows.startIndex, offsetBy: 1)); p("rows before end", g.rows.index(before: g.rows.endIndex))
p("sorted", g.sorted(on: n)); p("grouped keys", g.grouped(by: k).map { ($0.key ?? "nil", Array($0.group.rows.indices)) }); p("counts", g.grouped(by: k).counts(order: .descending)); p("joined", g.joined(f, on: "k").rows.count)
p("summary rows", g.summary(of: "n")); p("prefix of gap", Array(g.prefix(2).rows.indices)); p("suffix of gap", Array(g.suffix(2).rows.indices)); p("slice eq", g == f.filter(on: n) { [4,2,1].contains($0 ?? 0) }); p("range 1..<4 of gap", Array(g[1..<4].rows.indices))
for s in 0..<4 { let r = f.randomSplit(by: 0.4, seed: s); p("split \(s)", (Array(r.0.rows.indices), Array(r.1.rows.indices))) }
p("empty filter", f.filter(on: n) { _ in false }); let z = f.filter(on: n) { _ in false }; p("empty start/end", (z.rows.startIndex, z.rows.endIndex))
var m = f; m[g.rows.startIndex..<g.rows.endIndex].rows[1]["n"] = 77; p("write through range", m[n].map { $0 ?? -1 })
p("erased contiguous element 3", e[3]); p("typed element 3", t[3]); p("rows element 3", g.rows[3]["n"])
p("typed element 2 (gap)", t[2])
