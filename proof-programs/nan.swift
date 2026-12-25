import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
func p(_ l: String, _ v: Any?) { print("VAL", l, "=>", v.map { "\($0)" } ?? "nil") }
let which = CommandLine.arguments.last ?? ""
var f = DataFrame(); f.append(column: Column(name: "x", contents: [Double.nan, 1.5, nil, .nan, 1.5])); f.append(column: Column(name: "i", contents: [1,2,3,4,5]))
let x = ColumnID("x", Double.self)
func j(_ l: String, _ d: Data) { do { let f = try DataFrame(jsonData: d); p(l, "\(f.rows.count) \(f.columns.map { ($0.name, $0.wrappedElementType) })") } catch { p(l, "ERR \(type(of: error)) \(error)") } }
switch which {
case "a": p("group typed", f.grouped(by: x).map { ("\($0.key.map { "\($0)" } ?? "nil")", Array($0.group.rows.indices)) })
case "b": p("group untyped", f.grouped(by: "x").counts(order: .descending))
case "c": p("summary", f.summary(of: "x")); p("typed summary", f[x].summary())
case "d": p("typed distinct", f[x].distinct()); p("untyped distinct", f["x"].distinct()); let c = Column(name: "a", contents: [1,nil,nil,1,2,nil]); p("nil typed", c.distinct().map { $0 ?? -1 }); p("nil untyped", c.eraseToAnyColumn().distinct().count)
case "e": p("join nan", f.joined(f, on: "x").rows.count); p("sorted nan", f.sorted(on: x)["i"].map { $0 as! Int }); p("sorted nan desc", f.sorted(on: x, order: .descending)["i"].map { $0 as! Int })
case "f": j("bom", Data([0xEF,0xBB,0xBF]) + Data(#"[{"a":1}]"#.utf8)); j("utf16", #"[{"a":1}]"#.data(using: .utf16)!); j("trailing comma", Data(#"[{"a":1},]"#.utf8)); j("dup keys", Data(#"[{"a":1,"a":2}]"#.utf8)); j("object at top", Data(#"{"a":1}"#.utf8)); j("empty array", Data("[]".utf8)); j("empty", Data())
case "g": var g = DataFrame(); g.append(column: Column(name: "s", contents: ["a,\u{301}b", "q\"\u{301}z", "n\n\u{301}"])); p("csv accents", String(decoding: try g.csvRepresentation(), as: UTF8.self).debugDescription)
case "h": let d = Data(#"[{"a":[1,2],"o":{"b":1}}]"#.utf8); let q = try DataFrame(jsonData: d), r = try DataFrame(jsonData: d); p("equal frames", q == r); p("array column", (q["a"].wrappedElementType, q["o"].wrappedElementType))
case "i": var b = DataFrame(); b.append(column: Column(name: "n", contents: Array(0..<100_000))); b.append(column: Column(name: "m", contents: Array(0..<100_000))); let t = Date(); for i in 0..<2000 { b.rows[i]["n"] = 1 }; p("row write ms", Int(Date().timeIntervalSince(t) * 1000)); var c = DataFrame(); c.append(column: Column(name: "x", contents: Array(repeating: Double.nan, count: 20_000))); let u = Date(); _ = c.summary(); p("nan summary ms", Int(Date().timeIntervalSince(u) * 1000))
default: break }
