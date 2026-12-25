import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
enum E: String, Hashable { case a, b, c }
func s(_ c: AnyColumn) -> String { "\(c.name) \(c.wrappedElementType) \(c.map { $0.map { "\($0)" } ?? "nil" })" }
switch CommandLine.arguments[1] {
case "join":
  var l = DataFrame(); l.append(column: Column(name: "k", contents: [E.a, .b])); l.append(column: Column(name: "v", contents: [1, 2]))
  var r = DataFrame(); r.append(column: Column(name: "k", contents: [E.b, .c])); r.append(column: Column(name: "w", contents: [3, 4]))
  for (n, k) in [("right", JoinKind.right), ("full", .full)] { let j = l.joined(r, on: ColumnID("k", E.self), kind: k); print("VAL", n, j.columns.map(s)) }
  var t = DataFrame(); t.append(column: Column(name: "k", contents: ["b", "c"])); let j = l.joined(t, on: "k", kind: .full); print("VAL mixed", j.columns.map(s))
case "group":
  var l = DataFrame(); l.append(column: Column(name: "k", contents: [E.a, .b, .a])); l.append(column: Column(name: "v", contents: [1, 2, 3]))
  print("VAL counts typed", l.grouped(by: ColumnID("k", E.self)).counts().columns.map(s)); print("VAL counts name", l.grouped(by: "k").counts().columns.map(s))
  print("VAL sums", l.grouped(by: "k").sums("v", Int.self).columns.map(s)); print("VAL two", l.grouped(by: "k", "v").counts().columns.map(s))
default:
  var f = DataFrame(); f.append(column: Column(name: "d", contents: [-62135769600.0, -14825808000, -12219379200, -12219292800, -62167392000, -62198928000, 253402300800, 0.5].map { Date(timeIntervalSince1970: $0) }))
  print("VAL json", String(decoding: try f.jsonRepresentation(), as: UTF8.self)); print("VAL csv", String(decoding: try f.csvRepresentation(), as: UTF8.self).debugDescription)
}
