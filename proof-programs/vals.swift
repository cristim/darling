import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
func p(_ l: String, _ v: Any?) { print("VAL", l, "=>", v.map { "\($0)" } ?? "nil") }
func ints(_ c: AnyColumn) -> [String] { c.map { $0.map { "\($0)" } ?? "nil" } }
func json(_ s: String) throws -> DataFrame { try DataFrame(jsonData: Data(s.utf8)) }
switch CommandLine.arguments[1] {
case "a":
  for t in ["0001-01-01T00:00:00Z", "1500-03-01T00:00:00Z", "1582-10-04T00:00:00Z", "1582-10-10T00:00:00Z", "1582-10-15T00:00:00Z", "1600-01-01T00:00:00Z", "0000-01-01T00:00:00Z", "-0001-01-01T00:00:00Z", "10000-01-01T00:00:00Z", "99999-01-01T00:00:00Z", "2021-03-04T05:06:07+25:00", "2021-03-04T05:06:07+01", "2021-03-04T05:06:07 Z", "2021-03-04T05:06:07Zx", "20210304T050607", "2021"] {
    let v = try json("[{\"a\":\"\(t)\"}]")["a"][0]
    p("date \(t)", (v as? Date).map { "Date \($0.timeIntervalSince1970)" } ?? "\(type(of: v)) \(v ?? "nil")") }
case "b":
  let x = try json(#"[{"a":[1,2]}]"#), y = try json(#"[{"a":[1,3]}]"#), z = try json(#"[{"a":[1,2,3]}]"#)
  p("arrays differ in value ==", x == y); p("arrays differ in length ==", x == z)
  let o = try json(#"[{"o":{"b":1}}]"#), q = try json(#"[{"o":{"b":2}}]"#), r = try json(#"[{"o":{"c":1}}]"#)
  p("objects differ in value ==", o == q); p("objects differ in key ==", o == r)
  p("columns ==", x["a"] == y["a"]); p("ints differ ==", try json(#"[{"a":1}]"#) == json(#"[{"a":2}]"#))
case "c":
  var t = DataFrame(); t.append(column: Column(name: "age", contents: [10, 20, 30, 40])); t.append(column: Column(name: "n", contents: ["a", "b", "c", "d"]))
  var r = t; r.rows[0 ..< 2] = t.rows[2 ..< 4]; p("rows range set age", ints(r["age"])); p("rows range set n", ints(r["n"])); p("rows count", r.rows.count)
case "d":
  var h = DataFrame(); h.append(column: Column(name: "k", contents: ["a", nil])); h.append(column: Column(name: "i", contents: [1, 2]))
  for (n, k) in [("inner", JoinKind.inner), ("left", .left), ("right", .right), ("full", .full)] { let j = h.joined(h, on: "k", kind: k); p("nil join \(n)", j.rows.count); print(j) }
  var g = DataFrame(); g.append(column: Column(name: "k", contents: [String?.none, nil, "b"])); p("two nil against one", h.joined(g, on: "k").rows.count)
case "e":
  for v in [[Double.nan, 1.5, nil, .nan, 1.0], [1.5, .nan, 1.0], [.nan], [2, 1.5, .nan]] as [[Double?]] {
    let c = Column(name: "x", contents: v); p("min \(v.map { $0 ?? -1 })", c.min()); p("max", c.max()); p("numeric min", c.numericSummary().min); p("numeric max", c.numericSummary().max); p("erased", ints(c.eraseToAnyColumn())) }
case "f":
  let s = #"[{"a":1}]"#
  for (n, e) in [("utf16", String.Encoding.utf16), ("utf16LE", .utf16LittleEndian), ("utf16BE", .utf16BigEndian), ("utf32", .utf32), ("utf32LE", .utf32LittleEndian), ("utf32BE", .utf32BigEndian)] {
    let d = s.data(using: e)!; p("\(n) bytes", [UInt8](d.prefix(6)))
    do { p("\(n) read", try DataFrame(jsonData: d).rows.count) } catch { p("\(n) read", "ERR \(error)") } }
case "g":
  for t in ["[,]", "[{\"a\":1},,]", "[{\"a\":1,}]", "[{\"a\":[1,]}]", "[{\"a\":\"x,]\"}]"] { do { let f = try json(t); p("json \(t)", "\(f.rows.count) \(f.columns.map(\.name))") } catch { p("json \(t)", "ERR \(type(of: error))") } }
default:
  var a = DataFrame(); a.append(column: Column(name: "s", contents: ["q\"\u{301}z", "\"\u{301}", "a\"b", ",\u{301}", "x\"\u{301}y\"z"]))
  p("quotes", String(decoding: try a.csvRepresentation(), as: UTF8.self).debugDescription)
}
