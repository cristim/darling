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
p("summary rows", g.summary(of: "n")); p("prefix of gap", Array(g.prefix(2).rows.indices)); p("suffix of gap", Array(g.suffix(2).rows.indices)); p("slice eq", g == f.filter(on: n) { [4,2,1].contains($0 ?? 0) })
for s in 0..<4 { let r = f.randomSplit(by: 0.4, seed: s); p("split \(s)", (Array(r.0.rows.indices), Array(r.1.rows.indices))) }
p("empty filter", f.filter(on: n) { _ in false }); let z = f.filter(on: n) { _ in false }; p("empty start/end", (z.rows.startIndex, z.rows.endIndex))
var rt = DataFrame(); rt.append(column: Column(name: "n", contents: [1, nil])); rt.append(column: Column(name: "s", contents: ["q", "z"])); rt.append(column: Column(name: "d", contents: [Date(timeIntervalSince1970: 0), nil]))
let rb = try DataFrame(jsonData: try rt.jsonRepresentation()); p("roundtrip", rb.columns.map { ($0.name, $0.wrappedElementType, $0.missingCount) }); p("roundtrip equal", rb == rt)
var one = JSONWritingOptions(); one.sortKeys = true; p("nil column", String(decoding: try rt.jsonRepresentation(options: one), as: UTF8.self))
p("rows element 3", g.rows[3]["n"]); p("typed element 3", t[3]); p("erased element 3", e[3])
let which = CommandLine.arguments.last ?? ""
if which == "a" { p("typed element 2 (gap)", t[2]) }
if which == "b" { p("erased element 2 (gap)", e[2]) }
if which == "c" { p("rows element 2 (gap)", g.rows[2]["n"]) }
if which == "d" { p("range 1..<3 of gap", Array(g[1..<3].rows.indices)) }
if which == "e" { p("range 0..<2 of gap", Array(g[0..<2].rows.indices)) }
if which == "f" { p("range 1..<4 of plain slice", Array(f[1..<5][1..<4].rows.indices)) }
if which == "g" { p("range 0..<2 of plain slice", Array(f[1..<5][0..<2].rows.indices)) }
if which == "h" { p("typed range 1..<4 of gap", Array(t[1..<4].indices)) }
if which == "i" { var m = f; m[1..<4].rows[1]["n"] = 77; p("write through range", m[n].map { $0 ?? -1 }) }
