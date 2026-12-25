import Foundation
import TabularData
setvbuf(stdout, nil, _IONBF, 0)
func p(_ l: String, _ v: Any?) { print("VAL", l, "=>", v.map { "\($0)" } ?? "nil") }
func j(_ s: String) { do { let f = try DataFrame(jsonData: Data(#"[{"a":"\#(s)"}]"#.utf8)); p("json \(s)", "\(f["a"].wrappedElementType) \(f["a"][0] ?? "nil")") } catch { p("json \(s)", "error") } }
for s in ["2021-03-04T05:06:07Z","2021-03-04T05:06:07.123Z","2021-03-04T05:06:07+01:00","2021-03-04T05:06:07+0100","2021-03-04T05:06:07","2021-03-04 05:06:07Z","2021-03-04","2021-13-04T05:06:07Z","2021-02-30T05:06:07Z","2021-03-04T24:00:00Z","2021-03-04T05:06:60Z","20210304T050607Z","2021-3-4T5:6:7Z"," 2021-03-04T05:06:07Z","0001-01-01T00:00:00Z","2021-03-04t05:06:07z"] { j(s) }
func m(_ l: String, _ s: String) { do { let f = try DataFrame(jsonData: Data(s.utf8)); p(l, f["a"].map { $0.map { "\($0)" } ?? "nil" }.description + " \(f["a"].wrappedElementType)") } catch { p(l, "error") } }
m("json date and text", #"[{"a":"2021-03-04T05:06:07Z"},{"a":"x"}]"#); m("json text and date", #"[{"a":"x"},{"a":"2021-03-04T05:06:07Z"}]"#); m("json date and number", #"[{"a":"2021-03-04T05:06:07Z"},{"a":1}]"#); m("json date nil date", #"[{"a":"2021-03-04T05:06:07Z"},{"a":null},{"a":"2022-03-04T05:06:07Z"}]"#)
var f = DataFrame(); f.append(column: Column(name: "n", contents: [5,4,3,2,1])); let n = ColumnID("n", Int.self)
let g = f.filter(on: n) { [4,2,1].contains($0 ?? 0) }
let which = CommandLine.arguments.last ?? ""
if which == "a" { p("gap erased isNil", g["n"].isNil(at: 2)) }
if which == "b" { p("gap typed isNil", g[n].isNil(at: 2)) }
if which == "c" { var h = g; h.rows[2]["n"] = 9; p("gap row write", h.base[n].map { $0 ?? -1 }) }
if which == "d" { p("gap erased before start", g["n"][0]) }
if which == "e" { p("gap rows past end", g.rows[5]["n"]) }
